# M5 Metal · large fields

[Protocol](../../GROUPS.md) · [Raw samples](samples.csv) · [Load log](load.csv) · [Memory](memory.md) · [Transfers](transfers.md)

All times are median milliseconds per call. The last two columns compare each method with Taichi in the same round. Brackets show the middle half of the paired speedups. Logical GB/s assumes 20 bytes per gather and 36 per scatter.

| Grid · calls | Operation | Method | ms | Gcell/s | GB/s | Speedup [Q1–Q3] | Wins |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 2.59 | 12.93 | 258.70 | — | — |
| 4096 × 8192 · 10 | gather | pad4_256_1 | 2.21 | 15.18 | 303.63 | 1.18× [1.15–1.18] | 20/20 |
| 4096 × 8192 · 10 | gather | pad4_1024_1 | 2.13 | 15.73 | 314.58 | 1.22× [1.19–1.23] | 20/20 |
| 4096 × 8192 · 10 | gather | pad8_256_1 | 2.22 | 15.09 | 301.76 | 1.16× [1.13–1.17] | 20/20 |
| 4096 × 8192 · 10 | gather | pad8_1024_1 | 2.16 | 15.53 | 310.66 | 1.20× [1.16–1.21] | 19/20 |
| 8192 × 16384 · 10 | gather | Taichi | 10.26 | 13.08 | 261.61 | — | — |
| 8192 × 16384 · 10 | gather | pad4_256_1 | 8.75 | 15.33 | 306.61 | 1.17× [1.17–1.17] | 20/20 |
| 8192 × 16384 · 10 | gather | pad4_1024_1 | 8.36 | 16.06 | 321.11 | 1.23× [1.22–1.23] | 20/20 |
| 8192 × 16384 · 10 | gather | pad8_256_1 | 8.76 | 15.32 | 306.48 | 1.19× [1.17–1.19] | 20/20 |
| 8192 × 16384 · 10 | gather | pad8_1024_1 | 8.48 | 15.83 | 316.63 | 1.21× [1.21–1.22] | 20/20 |
| 4096 × 8192 · 10 | scatter | Taichi | 3.87 | 8.67 | 312.03 | — | — |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 3.29 | 10.20 | 367.08 | 1.18× [1.17–1.18] | 20/20 |
| 4096 × 8192 · 10 | scatter | owner4_1024_1 | 3.22 | 10.42 | 375.02 | 1.20× [1.20–1.21] | 20/20 |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 3.44 | 9.75 | 350.98 | 1.12× [1.07–1.14] | 20/20 |
| 4096 × 8192 · 10 | scatter | padScatter_1024_1 | 3.34 | 10.06 | 362.20 | 1.16× [1.15–1.16] | 20/20 |
| 8192 × 16384 · 10 | scatter | Taichi | 14.09 | 9.53 | 342.92 | — | — |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 13.08 | 10.26 | 369.44 | 1.08× [1.06–1.08] | 20/20 |
| 8192 × 16384 · 10 | scatter | owner4_1024_1 | 12.81 | 10.48 | 377.17 | 1.10× [1.09–1.10] | 20/20 |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 14.34 | 9.36 | 337.00 | 0.98× [0.97–0.98] | 0/20 |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 13.31 | 10.09 | 363.13 | 1.06× [1.03–1.06] | 20/20 |
