# M5 Metal · large fields

[Protocol](../../ATOMIC.md) · [Raw samples](samples.csv) · [Load log](load.csv) · [Memory](memory.md) · [Transfers](transfers.md)

All times are median milliseconds per call. The last two columns compare each method with Taichi in the same round. Brackets show the middle half of the paired speedups. Logical GB/s assumes 20 bytes per gather and 36 per scatter.

| Grid · calls | Operation | Method | ms | Gcell/s | GB/s | Speedup [Q1–Q3] | Wins |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 8192 × 16384 · 10 | scatter | Taichi | 14.22 | 9.44 | 339.69 | — | — |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 14.67 | 9.15 | 329.30 | 0.97× [0.94–0.97] | 0/12 |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 13.50 | 9.94 | 358.01 | 1.05× [1.02–1.05] | 11/12 |
| 8192 × 16384 · 10 | scatter | atTightSides_1024_1 | 13.77 | 9.74 | 350.79 | 1.03× [1.02–1.04] | 12/12 |
