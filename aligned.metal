#include <metal_stdlib>
using namespace metal;

// The first interior column starts 128 bytes into every row. The left
// halo is at column 31. Pitch includes any unused trailing alignment space.
template<uint V>
inline void aligned_gather(device const float *x, device float *y, uint4 shape, uint2 cell) {
    uint p = shape.x;
    uint c = cell.x * V;
    uint i = (cell.y+1) * p + 32 + c;
    if (c + V > shape.z) {
        for (uint j = c; j < shape.z; ++j, ++i)
            y[i] = x[i] + x[i-1] + x[i+1] + x[i+p];
        return;
    }
    device const float4 *a = reinterpret_cast<device const float4 *>(x+i);
    device const float4 *d = reinterpret_cast<device const float4 *>(x+i+p);
    device float4 *dst = reinterpret_cast<device float4 *>(y+i);
    float4 v = a[0];
    if (V == 4) {
        dst[0] = v + float4(x[i-1],v.xyz) + float4(v.yzw,x[i+4]) + d[0];
    } else {
        float4 w = a[1];
        dst[0] = v + float4(x[i-1],v.xyz) + float4(v.yzw,w.x) + d[0];
        dst[1] = w + float4(v.w,w.xyz) + float4(w.yzw,x[i+8]) + d[1];
    }
}

#define ROW_ARGS device const float *x [[buffer(0)]], device float *y [[buffer(1)]], \
                 constant uint4 &shape [[buffer(2)]], uint2 cell [[thread_position_in_grid]]

kernel void pad4(ROW_ARGS) { aligned_gather<4>(x,y,shape,cell); }
kernel void pad8(ROW_ARGS) { aligned_gather<8>(x,y,shape,cell); }

// Same four atomic writes as the original scatter. Only row layout changes.
kernel void padScatter(device const float *x [[buffer(0)]],
                       device atomic_float *y [[buffer(1)]],
                       constant uint4 &shape [[buffer(2)]],
                       uint2 cell [[thread_position_in_grid]]) {
    uint i = (cell.y + 1) * shape.x + 32 + cell.x;
    float v = x[i];
    atomic_fetch_add_explicit(y + i, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i - 1, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i + 1, v, memory_order_relaxed);
    atomic_fetch_add_explicit(y + i + shape.x, v, memory_order_relaxed);
}
