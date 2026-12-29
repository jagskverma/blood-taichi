# Peak process memory

Medians in MiB before export. Reduction relative to Taichi. Negative numbers indicate higher use. RSS and Darwin footprint overlap. Neither measures GPU allocation alone.

| Grid · calls | Operation | Method | RSS | Reduction | Footprint | Reduction |
|:--|:--|:--|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 343.63 | — | 621.84 | — |
| 4096 × 8192 · 10 | gather | gather4 | 404.52 | -17.72% | 425.20 | 31.62% |
| 4096 × 8192 · 10 | gather | tall4 | 404.53 | -17.72% | 425.21 | 31.62% |
| 8192 × 16384 · 10 | gather | Taichi | 1111.82 | — | 2158.59 | — |
| 8192 × 16384 · 10 | gather | gather4 | 1556.80 | -40.02% | 1578.06 | 26.89% |
| 8192 × 16384 · 10 | gather | tall4 | 1556.80 | -40.02% | 1578.06 | 26.89% |
| 4096 × 8192 · 100 | gather | Taichi | 343.65 | — | 621.85 | — |
| 4096 × 8192 · 100 | gather | gather4 | 404.53 | -17.72% | 425.20 | 31.62% |
| 4096 × 8192 · 100 | gather | tall4 | 404.52 | -17.71% | 425.19 | 31.63% |
| 4096 × 8192 · 10 | scatter | Taichi | 343.81 | — | 621.99 | — |
| 4096 × 8192 · 10 | scatter | scatter | 404.49 | -17.65% | 425.19 | 31.64% |
| 8192 × 16384 · 10 | scatter | Taichi | 1111.95 | — | 2158.67 | — |
| 8192 × 16384 · 10 | scatter | scatter | 1556.80 | -40.01% | 1578.07 | 26.90% |
