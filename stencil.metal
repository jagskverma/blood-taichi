#include <metal_stdlib>
using namespace metal;

// Exact logical extent, one thread per source cell. Both fields have a halo.
kernel void gather(device const float *x [[buffer(0)]],
                   device float *y [[buffer(1)]],
                   constant uint &pitch [[buffer(2)]],
                   uint2 cell [[thread_position_in_grid]]) {
    uint i = (cell.y + 1) * pitch + cell.x + 1;
    y[i] = x[i] + x[i - 1] + x[i + 1] + x[i + pitch];
}

kernel void scatter(device const float *x [[buffer(0)]],
                    device atomic_float *y [[buffer(1)]],
                    constant uint &pitch [[buffer(2)]],
                    uint2 cell [[thread_position_in_grid]]) {
    uint i = (cell.y + 1) * pitch + cell.x + 1;
    float v = x[i];
    atomic_fetch_add_explicit(y + i, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i - 1, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i + 1, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i + pitch, v, memory_order_relaxed);
}

// Four consecutive columns per thread. A row begins at an arbitrary f32
// alignment, so packed vectors are required. Scalar cleanup never crosses it.
kernel void gather4(device const float *x [[buffer(0)]],
                    device float *y [[buffer(1)]],
                    constant uint &pitch [[buffer(2)]],
                    uint2 cell [[thread_position_in_grid]]) {
    uint c = 4 * cell.x;
    uint i = (cell.y + 1) * pitch + c + 1;
    uint remaining = pitch - 2 - c;
    if (remaining >= 4) {
        float4 a = *reinterpret_cast<device const packed_float4 *>(x + i);
        float4 d = *reinterpret_cast<device const packed_float4 *>(x + i + pitch);
        float4 b(x[i - 1], a.xyz);
        float4 r(a.yzw, x[i + 4]);
        *reinterpret_cast<device packed_float4 *>(y + i) = packed_float4(a + b + r + d);
    } else {
        for (uint j = 0; j < remaining; ++j, ++i)
            y[i] = x[i] + x[i - 1] + x[i + 1] + x[i + pitch];
    }
}

// Each dispatch still evaluates the full stencil exactly once. Reuse the
// vector below as the center of the next row in the same thread.
inline float4 load4(device const float *p) {
    return *reinterpret_cast<device const packed_float4 *>(p);
}

inline void store4(device float *p, float4 v) {
    *reinterpret_cast<device packed_float4 *>(p) = packed_float4(v);
}

inline float4 sum4(device const float *p, float4 a, float4 d) {
    return a + float4(p[-1], a.xyz) + float4(a.yzw, p[4]) + d;
}

inline void scalar_tail(device const float *x, device float *y, uint i, uint pitch, uint count) {
    for (uint j = 0; j < count; ++j, ++i)
        y[i] = x[i] + x[i - 1] + x[i + 1] + x[i + pitch];
}

template<uint H>
inline void stripe(device const float *x, device float *y, uint2 size, uint2 cell) {
    uint p = size.x;
    uint i = (H * cell.y + 1) * p + 4 * cell.x + 1;
    uint n = min(H, size.y - H * cell.y);
    uint left = p - 2 - 4 * cell.x;
    if (left < 4) {
        for (uint j = 0; j < n; ++j) scalar_tail(x, y, i+j*p, p, left);
        return;
    }
    float4 a = load4(x + i);
    for (uint j = 0; j < n; ++j, i += p) {
        float4 d = load4(x + i + p);
        store4(y + i, sum4(x + i, a, d));
        a = d;
    }
}

#define GRID_ARGS device const float *x [[buffer(0)]], device float *y [[buffer(1)]], \
                  constant uint2 &size [[buffer(2)]], uint2 cell [[thread_position_in_grid]]

kernel void pair4(GRID_ARGS) { stripe<2>(x, y, size, cell); }
[[host_name("quad4")]] kernel void four_rows(GRID_ARGS) { stripe<4>(x, y, size, cell); }
kernel void tall4(GRID_ARGS) { stripe<8>(x, y, size, cell); }

kernel void wide8(GRID_ARGS) {
    uint p = size.x, col = 8 * cell.x, i = (cell.y + 1) * p + col + 1;
    uint left = p - 2 - col;
    if (left < 8) { scalar_tail(x, y, i, p, left); return; }
    float4 a = load4(x+i), b = load4(x+i+4);
    float4 d = load4(x+i+p), e = load4(x+i+4+p);
    store4(y+i, a + float4(x[i-1], a.xyz) + float4(a.yzw, b.x) + d);
    store4(y+i+4, b + float4(a.w, b.xyz) + float4(b.yzw, x[i+8]) + e);
}

// Align vector stores without changing the pitch or allocating another grid.
// The extra thread at the row end handles the scalar prefix.
kernel void aligned4(GRID_ARGS) {
    uint p = size.x, cols = p - 2, base = (cell.y + 1) * p + 1;
    uint front = min(cols, (4u - (base & 3u)) & 3u);
    uint offset = cell.x * 4;
    if (offset >= cols) { scalar_tail(x, y, base, p, front); return; }
    uint c = front + offset;
    if (c >= cols) return;
    uint i = base + c;
    if (cols - c < 4) { scalar_tail(x, y, i, p, cols-c); return; }
    float4 a = *reinterpret_cast<device const float4 *>(x+i);
    *reinterpret_cast<device float4 *>(y+i) = sum4(x+i, a, load4(x+i+p));
}
#undef GRID_ARGS
