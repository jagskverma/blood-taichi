# Peak process memory

Medians in MiB before export. Reduction relative to Taichi. Negative numbers indicate higher use. RSS and Darwin footprint overlap. Neither measures GPU allocation alone.

| Grid · calls | Operation | Method | RSS | Reduction | Footprint | Reduction |
|:--|:--|:--|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 343.74 | — | 621.95 | — |
| 4096 × 8192 · 10 | gather | gather4 | 404.52 | -17.68% | 425.23 | 31.63% |
| 4096 × 8192 · 10 | gather | pad4 | 406.35 | -18.21% | 427.13 | 31.33% |
| 4096 × 8192 · 10 | gather | pad8 | 406.38 | -18.22% | 427.14 | 31.32% |
| 8192 × 16384 · 10 | gather | Taichi | 1111.83 | — | 2158.60 | — |
| 8192 × 16384 · 10 | gather | gather4 | 1556.77 | -40.02% | 1578.07 | 26.89% |
| 8192 × 16384 · 10 | gather | pad4 | 1560.59 | -40.36% | 1581.92 | 26.72% |
| 8192 × 16384 · 10 | gather | pad8 | 1560.59 | -40.36% | 1581.92 | 26.72% |
| 4096 × 8192 · 100 | gather | Taichi | 343.72 | — | 621.91 | — |
| 4096 × 8192 · 100 | gather | gather4 | 404.56 | -17.70% | 425.24 | 31.62% |
| 4096 × 8192 · 100 | gather | pad4 | 406.42 | -18.24% | 427.16 | 31.31% |
| 4096 × 8192 · 100 | gather | pad8 | 406.41 | -18.24% | 427.14 | 31.32% |
| 4096 × 8192 · 10 | scatter | Taichi | 343.91 | — | 622.08 | — |
| 4096 × 8192 · 10 | scatter | scatter | 404.53 | -17.63% | 425.24 | 31.64% |
| 4096 × 8192 · 10 | scatter | padScatter | 406.39 | -18.17% | 427.14 | 31.34% |
| 8192 × 16384 · 10 | scatter | Taichi | 1112.02 | — | 2158.74 | — |
| 8192 × 16384 · 10 | scatter | scatter | 1556.81 | -40.00% | 1578.11 | 26.90% |
| 8192 × 16384 · 10 | scatter | padScatter | 1560.59 | -40.34% | 1581.92 | 26.72% |
