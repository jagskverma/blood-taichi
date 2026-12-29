# Median transfers and worker time

Milliseconds per process. Setup includes staging the input and clearing the destination. Export includes synchronized readback and file output. These phases include row packing and unpacking for the aligned variants. Total also includes launch, warmup and shutdown.

| Grid · calls | Operation | Method | Read | Setup | First | Timed batch | Export | Total |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| 8192 × 16384 · 10 | scatter | Taichi | 41.16 | 90.70 | 21.09 | 142.24 | 151.31 | 752.25 |
| 8192 × 16384 · 10 | scatter | padScatter_64_4 | 40.95 | 54.63 | 26.94 | 146.73 | 129.08 | 583.46 |
| 8192 × 16384 · 10 | scatter | padScatter_1024_1 | 41.15 | 55.52 | 26.79 | 134.97 | 126.96 | 559.92 |
| 8192 × 16384 · 10 | scatter | atTightSides_1024_1 | 41.18 | 54.59 | 26.77 | 137.74 | 126.57 | 560.83 |
