#include <metal_stdlib>
using namespace metal;

// All variants perform these same four independent device atomics per
// source. The order of the four distinct destinations can vary.
template<uint order>
inline void emit4(device atomic_float *d, uint p, float v) {
    if (order==1) atomic_fetch_add_explicit(d+p,v,memory_order_relaxed);
    if (order!=2) atomic_fetch_add_explicit(d,v,memory_order_relaxed);
    atomic_fetch_add_explicit(d-1,v,memory_order_relaxed);
    atomic_fetch_add_explicit(d+1,v,memory_order_relaxed);
    if (order==2) atomic_fetch_add_explicit(d,v,memory_order_relaxed);
    if (order!=1) atomic_fetch_add_explicit(d+p,v,memory_order_relaxed);
}

#define INPUTS device const float *x [[buffer(0)]], device atomic_float *y [[buffer(1)]], \
    constant uint4 &s [[buffer(2)]], uint2 t [[thread_position_in_grid]]
// s = physical pitch, rows, columns, first interior column
kernel void atDown(INPUTS) {
    uint i=(t.y+1)*s.x+s.w+t.x;
    emit4<1>(y+i,s.x,x[i]);
}
kernel void atSides(INPUTS) {
    uint i=(t.y+1)*s.x+s.w+t.x;
    emit4<2>(y+i,s.x,x[i]);
}

// Keep adjacent lanes on adjacent sources. Prefetch independent rows
// before the atomics. Each source still produces its own updates.
template<uint H>
inline void vertical(device const float *x, device atomic_float *y, uint4 s, uint2 t) {
    uint p=s.x, r=t.y*H, i=(r+1)*p+s.w+t.x;
    if (r+H<=s.y) {
        float a[H];
        #pragma unroll
        for (uint k=0; k<H; ++k) a[k]=x[i+k*p];
        #pragma unroll
        for (uint k=0; k<H; ++k) emit4<0>(y+i+k*p,p,a[k]);
    } else {
        for (; r<s.y; ++r,i+=p) emit4<0>(y+i,p,x[i]);
    }
}
kernel void atV2(INPUTS) { vertical<2>(x,y,s,t); }
kernel void atV4(INPUTS) { vertical<4>(x,y,s,t); }

// Launch a bounded number of rows and revisit the same column. A row
// belongs to exactly one thread for each residue modulo the grid height.
kernel void atStride(INPUTS, uint2 extent [[threads_per_grid]]) {
    uint i=(t.y+1)*s.x+s.w+t.x;
    for (uint r=t.y; r<s.y; r+=extent.y,i+=s.x*extent.y)
        emit4<0>(y+i,s.x,x[i]);
}
