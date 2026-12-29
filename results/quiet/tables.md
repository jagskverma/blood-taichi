# M5 Metal · large fields

[Protocol](../../QUIET.md) · [Raw samples](samples.csv) · [Load log](load.csv) · [Memory](memory.md) · [Transfers](transfers.md)

All times are median milliseconds per call. The last two columns compare each method with Taichi in the same round. Brackets show the middle half of the paired speedups. Logical GB/s assumes 20 bytes per gather and 36 per scatter.

| Grid · calls | Operation | Method | ms | Gcell/s | GB/s | Speedup [Q1–Q3] | Wins |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 2.59 | 12.95 | 259.04 | — | — |
| 4096 × 8192 · 10 | gather | gather4 | 2.58 | 12.99 | 259.77 | 0.99× [0.91–1.02] | 6/12 |
| 4096 × 8192 · 10 | gather | tall4 | 2.68 | 12.50 | 250.01 | 0.95× [0.87–1.00] | 3/12 |
| 8192 × 16384 · 10 | gather | Taichi | 10.37 | 12.94 | 258.87 | — | — |
| 8192 × 16384 · 10 | gather | gather4 | 10.56 | 12.71 | 254.14 | 0.99× [0.93–1.01] | 4/12 |
| 8192 × 16384 · 10 | gather | tall4 | 10.89 | 12.33 | 246.55 | 0.94× [0.91–0.99] | 2/12 |
| 4096 × 8192 · 100 | gather | Taichi | 2.56 | 13.09 | 261.80 | — | — |
| 4096 × 8192 · 100 | gather | gather4 | 2.55 | 13.16 | 263.14 | 1.01× [1.00–1.01] | 9/12 |
| 4096 × 8192 · 100 | gather | tall4 | 2.66 | 12.63 | 252.56 | 0.97× [0.93–0.98] | 0/12 |
| 4096 × 8192 · 10 | scatter | Taichi | 3.89 | 8.62 | 310.25 | — | — |
| 4096 × 8192 · 10 | scatter | scatter | 3.71 | 9.05 | 325.91 | 1.05× [1.04–1.08] | 12/12 |
| 8192 × 16384 · 10 | scatter | Taichi | 14.08 | 9.53 | 343.20 | — | — |
| 8192 × 16384 · 10 | scatter | scatter | 15.25 | 8.80 | 316.88 | 0.93× [0.91–0.95] | 0/12 |
