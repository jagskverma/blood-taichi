# Median transfers and worker time

Milliseconds per process. Setup includes staging the input and clearing the destination. Export includes synchronized readback and file output. These phases include row packing and unpacking for the aligned variants. Total also includes launch, warmup and shutdown.

| Grid · calls | Operation | Method | Read | Setup | First | Timed batch | Export | Total |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 10.56 | 36.48 | 9.57 | 25.93 | 56.30 | 334.47 |
| 4096 × 8192 · 10 | gather | gather4 | 12.95 | 15.89 | 8.51 | 25.79 | 36.00 | 163.56 |
| 4096 × 8192 · 10 | gather | pad4 | 11.66 | 15.73 | 7.93 | 22.23 | 36.26 | 155.75 |
| 4096 × 8192 · 10 | gather | pad8 | 12.88 | 16.54 | 8.24 | 22.29 | 34.94 | 155.69 |
| 8192 × 16384 · 10 | gather | Taichi | 39.82 | 93.11 | 16.10 | 102.37 | 185.80 | 704.96 |
| 8192 × 16384 · 10 | gather | gather4 | 39.93 | 54.61 | 26.85 | 103.63 | 139.23 | 510.77 |
| 8192 × 16384 · 10 | gather | pad4 | 39.70 | 55.02 | 24.47 | 88.14 | 140.80 | 478.61 |
| 8192 × 16384 · 10 | gather | pad8 | 39.73 | 56.10 | 24.97 | 86.95 | 138.77 | 476.57 |
| 4096 × 8192 · 100 | gather | Taichi | 10.53 | 36.45 | 9.63 | 258.02 | 55.04 | 799.75 |
| 4096 × 8192 · 100 | gather | gather4 | 12.82 | 16.04 | 8.50 | 256.36 | 36.64 | 627.92 |
| 4096 × 8192 · 100 | gather | pad4 | 12.97 | 17.08 | 8.35 | 219.68 | 37.89 | 557.93 |
| 4096 × 8192 · 100 | gather | pad8 | 12.77 | 16.26 | 8.28 | 221.19 | 37.54 | 559.83 |
| 4096 × 8192 · 10 | scatter | Taichi | 10.47 | 36.43 | 17.56 | 38.77 | 44.63 | 355.30 |
| 4096 × 8192 · 10 | scatter | scatter | 10.24 | 15.58 | 11.31 | 35.58 | 37.78 | 183.91 |
| 4096 × 8192 · 10 | scatter | padScatter | 10.38 | 15.77 | 11.33 | 35.19 | 35.33 | 183.05 |
| 8192 × 16384 · 10 | scatter | Taichi | 40.83 | 92.38 | 21.81 | 140.65 | 170.78 | 766.70 |
| 8192 × 16384 · 10 | scatter | scatter | 40.83 | 54.92 | 31.06 | 147.19 | 141.36 | 599.31 |
| 8192 × 16384 · 10 | scatter | padScatter | 40.72 | 55.74 | 31.09 | 148.12 | 148.04 | 605.50 |
