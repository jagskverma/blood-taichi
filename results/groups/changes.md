# Changing the threadgroup to 1024 × 1

The two columns of times show median ms per step for the same shader. Ratios compare the control with the new group in each round. Above 1× favors 1024 × 1. Brackets show the middle half of 20 pairs.

| Grid | Control | Control ms | 1024 × 1 ms | Group speedup [Q1–Q3] | Wins |
|:--|:--|--:|--:|--:|--:|
| 4096 × 8192 | pad4_256_1 | 2.21 | 2.13 | 1.04× [1.03–1.04] | 20/20 |
| 4096 × 8192 | pad8_256_1 | 2.22 | 2.16 | 1.03× [1.02–1.04] | 19/20 |
| 8192 × 16384 | pad4_256_1 | 8.75 | 8.36 | 1.05× [1.05–1.05] | 20/20 |
| 8192 × 16384 | pad8_256_1 | 8.76 | 8.48 | 1.02× [1.02–1.03] | 20/20 |
| 4096 × 8192 | owner4_128_2 | 3.29 | 3.22 | 1.02× [1.02–1.03] | 18/20 |
| 4096 × 8192 | padScatter_64_4 | 3.44 | 3.34 | 1.02× [1.02–1.09] | 19/20 |
| 8192 × 16384 | owner4_128_2 | 13.08 | 12.81 | 1.02× [1.02–1.02] | 19/20 |
| 8192 × 16384 | padScatter_64_4 | 14.34 | 13.31 | 1.08× [1.06–1.08] | 20/20 |
