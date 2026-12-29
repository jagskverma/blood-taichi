# Peak process memory

Medians in MiB before export. Reduction relative to Taichi. Negative numbers indicate higher use. RSS and Darwin footprint overlap. Neither measures GPU allocation alone.

| Grid · calls | Operation | Method | RSS | Reduction | Footprint | Reduction |
|:--|:--|:--|--:|--:|--:|--:|
| 8192 × 16384 · 10 | scatter | Taichi | 1111.95 | — | 2158.69 | — |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 1560.59 | -40.35% | 1581.85 | 26.72% |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 1560.63 | -40.35% | 1581.87 | 26.72% |
| 8192 × 16384 · 10 | scatter | atTightSides_1024_1 | 1556.80 | -40.01% | 1578.02 | 26.90% |
