# M5 Metal · large fields

[Protocol](../../QUIET.md) · [Raw samples](samples.csv) · [Load log](load.csv) · [Memory](memory.md) · [Transfers](transfers.md)

All times are median milliseconds per call. The last two columns compare each method with Taichi in the same round. Brackets show the middle half of the paired speedups. Logical GB/s assumes 20 bytes per gather and 36 per scatter.

| Grid · calls | Operation | Method | ms | Gcell/s | GB/s | Speedup [Q1–Q3] | Wins |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 2.59 | 12.94 | 258.81 | — | — |
| 4096 × 8192 · 10 | gather | gather4 | 2.58 | 13.01 | 260.19 | 1.00× [0.99–1.01] | 7/12 |
| 4096 × 8192 · 10 | gather | pad4 | 2.22 | 15.09 | 301.87 | 1.17× [1.14–1.17] | 12/12 |
| 4096 × 8192 · 10 | gather | pad8 | 2.23 | 15.05 | 301.09 | 1.16× [1.14–1.17] | 12/12 |
| 8192 × 16384 · 10 | gather | Taichi | 10.24 | 13.11 | 262.22 | — | — |
| 8192 × 16384 · 10 | gather | gather4 | 10.36 | 12.95 | 259.04 | 0.99× [0.98–1.00] | 1/12 |
| 8192 × 16384 · 10 | gather | pad4 | 8.81 | 15.23 | 304.55 | 1.16× [1.16–1.17] | 12/12 |
| 8192 × 16384 · 10 | gather | pad8 | 8.70 | 15.44 | 308.72 | 1.18× [1.16–1.18] | 12/12 |
| 4096 × 8192 · 100 | gather | Taichi | 2.58 | 13.00 | 260.09 | — | — |
| 4096 × 8192 · 100 | gather | gather4 | 2.56 | 13.09 | 261.78 | 1.00× [1.00–1.01] | 8/12 |
| 4096 × 8192 · 100 | gather | pad4 | 2.20 | 15.27 | 305.49 | 1.17× [1.16–1.18] | 12/12 |
| 4096 × 8192 · 100 | gather | pad8 | 2.21 | 15.17 | 303.40 | 1.17× [1.15–1.17] | 12/12 |
| 4096 × 8192 · 10 | scatter | Taichi | 3.88 | 8.66 | 311.59 | — | — |
| 4096 × 8192 · 10 | scatter | scatter | 3.56 | 9.43 | 339.48 | 1.09× [1.09–1.09] | 12/12 |
| 4096 × 8192 · 10 | scatter | padScatter | 3.52 | 9.54 | 343.27 | 1.10× [1.06–1.12] | 12/12 |
| 8192 × 16384 · 10 | scatter | Taichi | 14.07 | 9.54 | 343.53 | — | — |
| 8192 × 16384 · 10 | scatter | scatter | 14.72 | 9.12 | 328.27 | 0.96× [0.94–0.96] | 0/12 |
| 8192 × 16384 · 10 | scatter | padScatter | 14.81 | 9.06 | 326.22 | 0.95× [0.94–0.97] | 0/12 |
