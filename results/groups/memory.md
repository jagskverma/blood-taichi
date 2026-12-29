# Peak process memory

Medians in MiB before export. Reduction relative to Taichi. Negative numbers indicate higher use. RSS and Darwin footprint overlap. Neither measures GPU allocation alone.

| Grid · calls | Operation | Method | RSS | Reduction | Footprint | Reduction |
|:--|:--|:--|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 343.66 | — | 621.88 | — |
| 4096 × 8192 · 10 | gather | pad4_256_1 | 406.48 | -18.28% | 427.14 | 31.31% |
| 4096 × 8192 · 10 | gather | pad4_1024_1 | 406.48 | -18.28% | 427.13 | 31.32% |
| 4096 × 8192 · 10 | gather | pad8_256_1 | 406.47 | -18.28% | 427.13 | 31.32% |
| 4096 × 8192 · 10 | gather | pad8_1024_1 | 406.48 | -18.28% | 427.14 | 31.31% |
| 8192 × 16384 · 10 | gather | Taichi | 1111.88 | — | 2158.67 | — |
| 8192 × 16384 · 10 | gather | pad4_256_1 | 1560.69 | -40.36% | 1581.92 | 26.72% |
| 8192 × 16384 · 10 | gather | pad4_1024_1 | 1560.68 | -40.36% | 1581.92 | 26.72% |
| 8192 × 16384 · 10 | gather | pad8_256_1 | 1560.70 | -40.37% | 1581.94 | 26.72% |
| 8192 × 16384 · 10 | gather | pad8_1024_1 | 1560.69 | -40.36% | 1581.92 | 26.72% |
| 4096 × 8192 · 10 | scatter | Taichi | 343.86 | — | 622.02 | — |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 406.52 | -18.22% | 427.09 | 31.34% |
| 4096 × 8192 · 10 | scatter | owner4_1024_1 | 406.52 | -18.22% | 427.10 | 31.34% |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 406.44 | -18.20% | 427.09 | 31.34% |
| 4096 × 8192 · 10 | scatter | padScatter_1024_1 | 406.42 | -18.19% | 427.08 | 31.34% |
| 8192 × 16384 · 10 | scatter | Taichi | 1112.03 | — | 2158.77 | — |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 1560.76 | -40.35% | 1581.92 | 26.72% |
| 8192 × 16384 · 10 | scatter | owner4_1024_1 | 1560.75 | -40.35% | 1581.91 | 26.72% |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 1560.67 | -40.34% | 1581.91 | 26.72% |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 1560.67 | -40.34% | 1581.90 | 26.72% |
