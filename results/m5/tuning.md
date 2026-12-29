# Metal gather follow-up

Eight new trials per method, interleaved on each grid. Times are median µs per step. Speedups are paired Taichi time divided by native time [Q1–Q3]. Group dimensions are threads, with columns first. [Raw trials](tuning.csv) · [Protocol](../../M5.md)

| Grid · calls | Method | Group | Cells per thread | µs | Gcell/s | Logical GB/s | Speedup | RSS MiB | Footprint MiB |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 · 100 | Taichi | auto | auto | 3746.22 | 8.96 | 179.14 | 1.00× [1.00–1.00] | 339.78 | 617.97 |
| 4096 × 8192 · 100 | Blood | 32 × 8 | 1 | 4359.90 | 7.70 | 153.92 | 0.85× [0.82–0.86] | 400.09 | 420.87 |
| 4096 × 8192 · 100 | Blood | 256 × 1 | 1 | 4144.38 | 8.10 | 161.93 | 0.90× [0.88–0.93] | 399.92 | 420.69 |
| 4096 × 8192 · 100 | Blood | 256 × 1 | 4 | 3559.87 | 9.43 | 188.52 | 1.06× [0.98–1.09] | 400.01 | 420.78 |
| 8192 × 16384 · 10 | Taichi | auto | auto | 15062.86 | 8.91 | 178.21 | 1.00× [1.00–1.00] | 1107.75 | 2154.52 |
| 8192 × 16384 · 10 | Blood | 32 × 8 | 1 | 19803.49 | 6.78 | 135.55 | 0.77× [0.75–0.79] | 1552.33 | 1573.70 |
| 8192 × 16384 · 10 | Blood | 256 × 1 | 1 | 17810.71 | 7.54 | 150.72 | 0.87× [0.85–0.93] | 1552.27 | 1573.64 |
| 8192 × 16384 · 10 | Blood | 256 × 1 | 4 | 14691.84 | 9.14 | 182.71 | 1.03× [0.95–1.09] | 1552.38 | 1573.74 |
