# Median transfers and worker time

Milliseconds per process. Setup includes staging the input and clearing the destination. Export includes synchronized readback and file output. These phases include row packing and unpacking for the aligned variants. Total also includes launch, warmup and shutdown.

| Grid · calls | Operation | Method | Read | Setup | First | Timed batch | Export | Total |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 · 10 | gather | Taichi | 11.48 | 35.95 | 9.41 | 25.91 | 49.24 | 338.65 |
| 4096 × 8192 · 10 | gather | gather4 | 11.25 | 15.94 | 8.24 | 25.83 | 31.41 | 159.01 |
| 4096 × 8192 · 10 | gather | tall4 | 11.26 | 16.47 | 9.70 | 26.84 | 31.09 | 166.31 |
| 8192 × 16384 · 10 | gather | Taichi | 38.85 | 103.38 | 16.35 | 103.69 | 186.70 | 728.76 |
| 8192 × 16384 · 10 | gather | gather4 | 38.64 | 61.11 | 29.48 | 105.63 | 131.26 | 517.11 |
| 8192 × 16384 · 10 | gather | tall4 | 38.92 | 60.08 | 32.25 | 108.88 | 128.48 | 525.11 |
| 4096 × 8192 · 100 | gather | Taichi | 10.86 | 36.60 | 9.34 | 256.33 | 51.43 | 794.79 |
| 4096 × 8192 · 100 | gather | gather4 | 11.65 | 15.75 | 8.45 | 255.03 | 31.24 | 620.55 |
| 4096 × 8192 · 100 | gather | tall4 | 12.76 | 15.97 | 9.90 | 265.71 | 31.40 | 642.98 |
| 4096 × 8192 · 10 | scatter | Taichi | 10.71 | 37.57 | 18.05 | 38.94 | 47.60 | 362.56 |
| 4096 × 8192 · 10 | scatter | scatter | 10.61 | 15.88 | 11.18 | 37.06 | 38.33 | 188.73 |
| 8192 × 16384 · 10 | scatter | Taichi | 41.20 | 105.70 | 22.84 | 140.79 | 181.83 | 798.76 |
| 8192 × 16384 · 10 | scatter | scatter | 42.20 | 63.07 | 35.04 | 152.48 | 152.36 | 635.63 |
