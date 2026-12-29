#include <metal_stdlib>
using namespace metal;

#define ARGS(T) device const float *x [[buffer(0)]], device T *y [[buffer(1)]], \
                constant uint4 &s [[buffer(2)]], uint2 t [[thread_position_in_grid]]

inline void add(device atomic_float *d, float v) {
    atomic_fetch_add_explicit(d,v,memory_order_relaxed);
}

// One thread owns a tile of sources. With fold=false, issue all four
// atomic adds per source. With fold=true, combine only within this tile.
template<uint H, bool fold>
inline void push(device const float *x, device atomic_float *y, uint4 s, uint2 t) {
    uint p=s.x, r=t.y*H, c=t.x*4, i=(r+1)*p+32+c;
    uint h=min(H,s.y-r);
    if (c+4>s.z) {
        for (uint k=0; k<h; ++k,i+=p)
            for (uint j=0; j<s.z-c; ++j) {
                float v=x[i+j];
                add(y+i+j,v); add(y+i+j-1,v); add(y+i+j+1,v); add(y+i+j+p,v);
            }
        return;
    }
    float4 prev=0;
    for (uint k=0; k<h; ++k,i+=p) {
        float4 a=*reinterpret_cast<device const float4 *>(x+i);
        if (fold) {
            float4 sum=a+float4(0,a.xyz)+float4(a.yzw,0)+prev;
            for (uint j=0; j<4; ++j) add(y+i+j,sum[j]);
            add(y+i-1,a.x);
            add(y+i+4,a.w);
            prev=a;
        } else {
            for (uint j=0; j<4; ++j) {
                add(y+i+j,a[j]); add(y+i+j-1,a[j]); add(y+i+j+1,a[j]); add(y+i+j+p,a[j]);
            }
        }
    }
    if (fold) for (uint j=0; j<4; ++j) add(y+i+j,prev[j]);
}

kernel void push4(ARGS(atomic_float)) { push<1,false>(x,y,s,t); }
kernel void fold4(ARGS(atomic_float)) { push<1,true>(x,y,s,t); }
kernel void foldTile(ARGS(atomic_float)) { push<4,true>(x,y,s,t); }

// Invert the dense scatter. Each destination receives contributions from
// above, left, self and right. Only interior cells are sources. Boundary
// threads also own the three outgoing halo strips. Never touch a corner.
template<uint V>
inline void own(device const float *x, device float *y, uint4 s, uint2 t) {
    uint p=s.x, c=t.x*V, n=min(V,s.z-c), i=(t.y+1)*p+32+c;
    if (c==0) y[i-1]+=x[i];
    if (c+n==s.z) y[i+n]+=x[i+n-1];
    if (V==1 || n<V) {
        for (uint j=0; j<n; ++j,++i) {
            float v=y[i];
            if (t.y) v+=x[i-p];
            if (c+j) v+=x[i-1];
            v+=x[i];
            if (c+j+1<s.z) v+=x[i+1];
            y[i]=v;
            if (t.y+1==s.y) y[i+p]+=x[i];
        }
        return;
    }
    device const float4 *a=reinterpret_cast<device const float4 *>(x+i);
    device const float4 *up=reinterpret_cast<device const float4 *>(x+i-p);
    device float4 *out=reinterpret_cast<device float4 *>(y+i);
    for (uint j=0; j<V/4; ++j) {
        float4 z=a[j], v=out[j];
        if (t.y) v+=up[j];
        v+=float4(c+4*j ? x[i+4*j-1] : 0.0f,z.xyz);
        v+=z;
        v+=float4(z.yzw,c+4*j+4<s.z ? x[i+4*j+4] : 0.0f);
        out[j]=v;
        if (t.y+1==s.y) out[j+p/4]+=z;
    }
}
kernel void owner(ARGS(float)) { own<1>(x,y,s,t); }
kernel void owner4(ARGS(float)) { own<4>(x,y,s,t); }
kernel void owner8(ARGS(float)) { own<8>(x,y,s,t); }
