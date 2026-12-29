# Peak process memory

Medians in MiB before export. Reduction relative to Taichi. Negative numbers indicate higher use. RSS and Darwin footprint overlap. Neither measures GPU allocation alone.

| Grid · calls | Operation | Method | RSS | Reduction | Footprint | Reduction |
|:--|:--|:--|--:|--:|--:|--:|
| 4096 × 8192 · 10 | scatter | Taichi | 343.81 | — | 621.99 | — |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 406.38 | -18.20% | 427.09 | 31.33% |
| 4096 × 8192 · 10 | scatter | foldTile_256_1 | 406.45 | -18.22% | 427.13 | 31.33% |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 406.46 | -18.22% | 427.09 | 31.33% |
| 8192 × 16384 · 10 | scatter | Taichi | 1112.09 | — | 2158.81 | — |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 1560.58 | -40.33% | 1581.87 | 26.73% |
| 8192 × 16384 · 10 | scatter | foldTile_256_1 | 1560.70 | -40.34% | 1581.95 | 26.72% |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 1560.66 | -40.34% | 1581.87 | 26.73% |
