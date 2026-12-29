# Scatter screen on 8192 × 16384

Median milliseconds per step across three five-call batches by threadgroup size. [Raw data](search.csv) · [Starting load](load.csv) · [Confirmation](../tables.md)

| Kernel | 32 × 8 | 256 × 1 | 64 × 4 | 128 × 2 |
|:--|--:|--:|--:|--:|
| scatter | 15.70 | 14.99 | 15.06 | 15.20 |
| padScatter | 15.11 | 14.98 | 14.66 | 15.30 |
| push4 | 16.79 | 16.84 | 16.99 | 16.71 |
| fold4 | 16.74 | 15.78 | 15.93 | 16.12 |
| foldTile | 15.76 | 15.08 | 15.42 | 15.81 |
| owner | 14.36 | 14.09 | 14.25 | 13.94 |
| owner4 | 13.76 | 14.03 | 13.76 | 13.55 |
| owner8 | 14.72 | 13.86 | 14.03 | 13.88 |
