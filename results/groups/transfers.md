# Median transfers and worker time

Milliseconds per process. Setup includes staging the input and clearing the destination. Export includes synchronized readback and file output. These phases include row packing and unpacking for the aligned variants. Total also includes launch, warmup and shutdown.

| Grid · calls | Operation | Method | Read | Setup | First | Timed batch | Export | Total |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 11.25 | 36.84 | 9.63 | 25.94 | 47.48 | 326.22 |
| 4096 × 8192 · 10 | gather | pad4_256_1 | 11.73 | 16.80 | 8.45 | 22.10 | 31.23 | 151.59 |
| 4096 × 8192 · 10 | gather | pad4_1024_1 | 11.23 | 16.26 | 8.14 | 21.33 | 31.49 | 147.99 |
| 4096 × 8192 · 10 | gather | pad8_256_1 | 11.88 | 16.54 | 8.29 | 22.24 | 31.11 | 153.47 |
| 4096 × 8192 · 10 | gather | pad8_1024_1 | 13.35 | 16.91 | 8.61 | 21.60 | 31.04 | 151.85 |
| 8192 × 16384 · 10 | gather | Taichi | 42.52 | 100.81 | 16.07 | 102.61 | 191.01 | 719.37 |
| 8192 × 16384 · 10 | gather | pad4_256_1 | 42.67 | 58.62 | 26.39 | 87.55 | 131.92 | 477.83 |
| 8192 × 16384 · 10 | gather | pad4_1024_1 | 42.52 | 58.20 | 25.87 | 83.59 | 130.98 | 466.20 |
| 8192 × 16384 · 10 | gather | pad8_256_1 | 42.95 | 58.01 | 26.61 | 87.59 | 129.88 | 472.23 |
| 8192 × 16384 · 10 | gather | pad8_1024_1 | 42.29 | 57.76 | 26.16 | 84.78 | 130.17 | 468.00 |
| 4096 × 8192 · 10 | scatter | Taichi | 11.14 | 36.54 | 16.78 | 38.71 | 39.77 | 347.79 |
| 4096 × 8192 · 10 | scatter | owner4_128_2 | 13.19 | 15.48 | 9.73 | 32.91 | 30.66 | 172.14 |
| 4096 × 8192 · 10 | scatter | owner4_1024_1 | 13.59 | 15.59 | 9.70 | 32.21 | 30.66 | 169.79 |
| 4096 × 8192 · 10 | scatter | padScatter_64_4 | 13.59 | 16.33 | 12.01 | 34.42 | 31.00 | 178.63 |
| 4096 × 8192 · 10 | scatter | padScatter_1024_1 | 12.54 | 15.35 | 10.63 | 33.35 | 31.18 | 173.31 |
| 8192 × 16384 · 10 | scatter | Taichi | 41.15 | 97.23 | 21.15 | 140.90 | 159.10 | 763.31 |
| 8192 × 16384 · 10 | scatter | owner4_128_2 | 41.47 | 57.33 | 30.48 | 130.79 | 131.57 | 560.59 |
| 8192 × 16384 · 10 | scatter | owner4_1024_1 | 41.42 | 57.37 | 30.02 | 128.11 | 128.40 | 550.13 |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 41.44 | 57.57 | 33.22 | 143.38 | 131.88 | 586.93 |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 41.58 | 57.39 | 31.19 | 133.06 | 134.36 | 568.46 |
