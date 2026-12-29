# M5 Metal · dense scatter

[Paired results](results/scatter/tables.md) · [Chart](results/scatter/metal.svg) · [Memory](results/scatter/memory.md) · [Worker phases](results/scatter/transfers.md) · [Replay](README.md#large-grid-scatter)

**Yes, for the dense fixed-offset operation.** Use `m5.open(rows,cols,"owner4_128_2")`. At 8192 × 16384 it saved about 0.56 ms per step and beat Taichi in 11 of 12 paired rounds. The [subsequent atomic study](ATOMIC.md) also beat Taichi with the original scatter algorithm by changing threadgroup shape.

| Grid | Taichi Metal | Direct atomics | Local sums | Destination ownership | Ownership speedup [Q1–Q3] | Wins |
|:--|--:|--:|--:|--:|--:|--:|
| 4096 × 8192 | 3.95 ms | 3.59 ms | 3.81 ms | **3.45 ms** | 1.14× [1.12–1.15] | 12/12 |
| 8192 × 16384 | 14.33 ms | 15.35 ms | 15.26 ms | **13.78 ms** | 1.04× [1.02–1.05] | 11/12 |

![Paired scatter speedups against Taichi](results/scatter/metal.svg)

The larger grid has 134,217,728 logical sources. Ownership delivered 9.74 billion source updates/s, versus 9.36 billion for Taichi. The win is small. One paired round took 14.59 ms for ownership and favored Taichi. Reducing atomic counts alone did not close the gap. Both source-based methods lost every large-grid pair at a paired speedup of 0.94×. At the smaller size all three native methods won every pair.

**Starting load.** The [M5 host](results/scatter/host.txt) ran macOS 27.2.1 with 24 GiB of unified memory. After heavy concurrent rendering, I waited for five [GPU readings](results/scatter/before-launch.csv) at or below 10% about four seconds apart before launching confirmation. The [round gate](results/scatter/load.csv) used the same thresholds as before. It rejected 52 readings and accepted 24. CPU idle ranged from 75.71% to 85.56% with a median of 81.72%. GPU use ranged from 0% to 10% with a median of 9%. The [previous aligned run](QUIET.md) had 0% reported GPU use at every start. Compare within rounds. These readings cannot exclude activity during a batch. No admitted sample was dropped.

**Memory and startup.** At the larger size, median peak process footprint fell 26.73%, from 2,158.81 MiB to 1,581.87 MiB. Peak RSS increased 40.34%, from 1,112.09 MiB to 1,560.66 MiB. These counters cover different parts of process and shared memory. They do not isolate device memory. The first synchronized call was slightly slower for ownership at 22.56 ms versus 21.27 ms. The whole worker took 547 ms versus 747 ms, including startup, input, warmup and export. Python and Taichi runtime costs affect this total.

## What each kernel computes

Each interior source adds its value to four destinations on every call. They are self, left, right and **below**. The output starts at zero once and accumulates across calls. The side and bottom halo strips receive contributions. The top strip and all four corners stay zero. There is no feedback into the source.

- **Direct atomics** issue all four atomic adds per source. The screen compares compact scalar `scatter`, aligned scalar `padScatter` and aligned four-source `push4`.
- **Local sums** still push from the source. A thread combines contributions to the same destination inside a 1 × 4 strip or a 4 × 4 tile. It sends side and bottom contributions across tile boundaries with atomics. A full 4 × 4 tile uses 28 atomics instead of 64. Partial columns use direct scatter.
- **Destination ownership** assigns one thread to one, four or eight output columns. It reads the previous output and adds inputs from above, left, self and right where present. Edge threads also update the outgoing halo. This eliminates conflicting stores. It works because the dense stencil has fixed offsets. The underlying algorithm differs from an atomic scatter. The ordinary gather shader would read below, overwrite the destination and miss the outgoing halo.

All aligned kernels use 128-byte row alignment, the same padding strategy as [the gather study](QUIET.md). No kernel fuses steps or scales a single result by the repeat count. Different summation orders can round differently for general floats. The comparison uses exact multiples of 1/4096, with no tolerance.

## Measurement

The reference is the [pinned Taichi microbenchmark](NOTICE.md) running on Taichi 1.7.4 Metal. Its [adapter](comparison/adapter.py) preserves the scatter body and repeat count, adds a one-cell halo and restricts sources to the interior. This avoids invalid stock boundary accesses. The adapter supplies the same seeded f32 bytes and replaces the timer. CPU fallback and fast math are disabled. Each worker uses one host compute thread. The GPU chooses its own scheduling.

The [screen](results/scatter/search/table.md) uses three passes with rotated order on 8192 × 16384. Each block starts with a load check and tests eight implementations for one threadgroup shape. Each candidate gets two warmup calls and five measured calls. The three-call small-grid checks in the screen run without gating. The screen uses a shared process and has no Taichi timings. It selects the lowest median in each family for both confirmation sizes.

The [confirmation](results/scatter/samples.csv) starts fresh worker processes. Each round contains all four methods. Each method appears three times in every position over 12 rounds per grid. Warmup takes ten calls, with synchronization after the first and tenth. A timed batch includes ten calls and the wait for completion. Compilation, input staging, readback and file I/O fall outside this interval. The native driver encodes ten dispatches in one command buffer. Taichi manages its own submission. The comparison includes host dispatch overhead. It measures warm application time on this host.

Speedup is the median of 12 within-round Taichi/Blood time ratios. Brackets give the medians of the lower and upper halves. This spread is descriptive. Logical bandwidth counts one f32 input and four f32 read-modify-writes, or 36 bytes per source, for every method. Local merging, cache reuse and output ownership change physical traffic. The figures do not measure DRAM bandwidth.

## Development evidence

[All 320 screened outputs](results/scatter/search/search.csv) matched the oracle. The [screen load log](results/scatter/search/load.csv) includes 12 accepted and 1,777 rejected checks. A busy-host stop restarts the attempt counter on resume. Some blocks ran slowly despite passing the starting gate. In one late block, the direct compact kernel took 61.18 ms per step. All samples remain in the data. Treat the screen as a selection step only.

| Family | Selected pipeline | Threadgroup | Screen median |
|:--|:--|--:|--:|
| Direct | padScatter | 64 × 4 | 14.66 ms |
| Local sums | foldTile | 256 × 1 | 15.08 ms |
| Destination ownership | owner4 | 128 × 2 | 13.55 ms |

The standalone [signed test](m5study.blood) compares each of the eight kernels with seven serial Blood scatters on eight shapes. It uses nonzero input halo sentinels and checks the entire output after two batches. The confirmation adds [independent preflight comparisons](results/scatter/checks.csv) with Taichi on five small shapes and both large grids. Every timed worker also exports every output and halo cell for exact comparison with the Blood oracle after 20 calls.
