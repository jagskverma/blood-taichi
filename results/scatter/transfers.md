# Median transfers and worker time

Milliseconds per process. Setup includes staging the input and clearing the destination. Export includes synchronized readback and file output. These phases include row packing and unpacking for the aligned variants. Total also includes launch, warmup and shutdown.

| Grid · calls | Operation | Method | Read | Setup | First | Timed batch | Export | Total |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | scatter | Taichi | 10.07 | 32.82 | 10.57 | 39.49 | 43.37 | 348.18 |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 10.48 | 16.05 | 7.92 | 35.87 | 39.53 | 184.61 |
| 4096 × 8192 · 10 | scatter | foldTile_256_1 | 11.12 | 16.55 | 8.23 | 38.10 | 35.44 | 187.03 |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 11.59 | 16.31 | 8.51 | 34.54 | 35.88 | 178.77 |
| 8192 × 16384 · 10 | scatter | Taichi | 35.93 | 77.52 | 21.27 | 143.33 | 161.73 | 746.72 |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 36.17 | 48.88 | 22.66 | 153.53 | 109.78 | 563.91 |
| 8192 × 16384 · 10 | scatter | foldTile_256_1 | 36.49 | 49.24 | 23.02 | 152.64 | 114.14 | 570.51 |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 36.23 | 49.14 | 22.56 | 137.75 | 120.98 | 547.32 |
