# M5 Metal · large fields

[Protocol](../../SCATTER.md) · [Raw samples](samples.csv) · [Load log](load.csv) · [Memory](memory.md) · [Transfers](transfers.md)

All times are median milliseconds per call. The last two columns compare each method with Taichi in the same round. Brackets show the middle half of the paired speedups. Logical GB/s assumes 20 bytes per gather and 36 per scatter.

| Grid · calls | Operation | Method | ms | Gcell/s | GB/s | Speedup [Q1–Q3] | Wins |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | scatter | Taichi | 3.95 | 8.50 | 305.91 | — | — |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 3.59 | 9.35 | 336.76 | 1.10× [1.08–1.11] | 12/12 |
| 4096 × 8192 · 10 | scatter | foldTile_256_1 | 3.81 | 8.81 | 317.04 | 1.04× [1.03–1.04] | 12/12 |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 3.45 | 9.71 | 349.68 | 1.14× [1.12–1.15] | 12/12 |
| 8192 × 16384 · 10 | scatter | Taichi | 14.33 | 9.36 | 337.11 | — | — |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 15.35 | 8.74 | 314.71 | 0.94× [0.92–0.96] | 0/12 |
| 8192 × 16384 · 10 | scatter | foldTile_256_1 | 15.26 | 8.79 | 316.54 | 0.94× [0.92–0.95] | 0/12 |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 13.78 | 9.74 | 350.77 | 1.04× [1.02–1.05] | 11/12 |
