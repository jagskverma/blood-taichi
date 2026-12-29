# M5 Metal · large-grid results

For scatter, see the [later three-way optimization study](SCATTER.md). It adds destination ownership and tests the original atomic approach separately.

**Yes. With aligned rows, Blood’s native Metal gather beat Taichi Metal at both large sizes.** On the 134-million-cell grid, the eight-cell kernel averaged 8.70 ms per step in the median batch. Taichi took 10.24 ms. The paired speedup was **1.18×**, with the middle half between 1.16× and 1.18×. The native kernel won all 12 rounds.

[Aligned comparison](results/aligned/tables.md) · [Compact comparison](results/quiet/tables.md) · [Build and rerun](README.md#large-grid-metal-comparison-under-low-starting-load) · [Language decisions](DECISIONS.md)

## What to run

The times below are warm milliseconds per call. Each row compares implementations from the same 12 rounds. Speedup is the median of the paired ratios. A speedup above 1× favors Blood.

| Logical grid | Operation | Calls | Taichi Metal | Blood + Metal | Kernel | Speedup | Wins |
|:--|:--|--:|--:|--:|:--|--:|--:|
| 4096 × 8192 | Gather | 10 | 2.59 | 2.22 | pad4 | 1.17× | 12/12 |
| 4096 × 8192 | Gather | 100 | 2.58 | 2.20 | pad4 | 1.17× | 12/12 |
| 8192 × 16384 | Gather | 10 | 10.24 | 8.70 | pad8 | 1.18× | 12/12 |
| 4096 × 8192 | Scatter | 10 | 3.88 | 3.52 | padScatter | 1.10× | 12/12 |
| 8192 × 16384 | Scatter | 10 | 14.07 | 14.81 | padScatter | 0.95× | 0/12 |

These are the lowest-median aligned gather choices per size. Both aligned gather variants won every pair, including the sustained run. The difference between the two is small. For a single gather implementation, use `pad4`. For the largest scatter, Taichi was faster than both native variants. Within Blood, the compact scatter at 14.72 ms was slightly faster than padScatter there.

**Starting load.** All 60 rounds in the aligned study started with 0% reported GPU use. Median CPU idle was 84.2%, with a minimum of 76.57%. The gate rejected 51 busy readings before admitting those rounds. In the compact study, median CPU idle was 81.5% and measured GPU use ranged from 0% to 9%. No other session was paused. These are pre-round observations. They cannot exclude background work during timing.

![Paired Metal results with aligned rows](results/aligned/metal.svg)

## Cost of the improvement

On the largest gather, the aligned eight-cell kernel reached 15.44 billion cell updates per second. Its 308.72 logical GB/s counts four reads and one write per cell. This is an algorithmic rate, not measured DRAM traffic.

Compared with compact gather4 in the same study, median native setup rose from 54.61 to 56.10 ms. The ten-call timed batch fell from 103.63 to 86.95 ms. Export including file I/O took 138.77 ms. These results favor reusing resident grids. They do not predict the latency of an isolated call with fresh data.

Peak RSS for pad8 was 1560.59 MiB versus 1111.83 MiB for Taichi, 40.36% higher. Darwin peak physical footprint was 1581.92 versus 2158.60 MiB, 26.72% lower. The two counters account for shared allocations differently. Neither is a GPU-only measure.

## What did not work

The first optimization reused input vectors across eight output rows. In the [compact-layout run](results/quiet/tables.md), this approach won only 3/12 and 2/12 of the short gather pairs, and 0/12 of the sustained pairs. The earlier four-cell kernel remained close to parity. Reducing explicit loads in shader source did not translate to lower elapsed time.

![Compact comparison](results/quiet/metal.svg)

The aligned study therefore reran Taichi and the compact four-cell kernel, adding two aligned variants. Each study has its own control. Differences between separate studies can reflect host conditions.

## Experiment 1 · Reusing rows

Each thread in the previous `gather4` kernel computes four adjacent columns of one row. In `tall4` a thread computes those columns for up to eight rows. The vector read from below becomes the center vector of the next row. A full thread now needs nine four-float center/below loads instead of sixteen in the source, plus the two horizontal edge reads per row. This counts shader operations. Caching and compiler transformations affect actual traffic.

The workgroup is 256 × 1 threads. Partial row groups and scalar column tails preserve the one-cell halo. Every call still computes every logical output, including on the last row. There is no reuse across calls. The scatter kernel in this experiment is unchanged.

### Selection and validation

The [screen](results/quiet/search.csv) compared six layouts in six group shapes, with three development timings on each large grid. Selection used the geometric mean of the two median times, which weights relative improvements equally. The following four candidates ranked highest. Development timings include host contention and are excluded from the Taichi comparison.

| Candidate | Group | 4096 × 8192 ms | 8192 × 16384 ms |
|:--|:--|--:|--:|
| Eight rows of four cells | 256 × 1 | 3.204 | 12.432 |
| Eight rows of four cells | 128 × 4 | 3.312 | 12.418 |
| Eight rows of four cells | 64 × 4 | 3.376 | 12.672 |
| Eight cells across | 128 × 4 | 3.377 | 12.826 |
| Earlier four-cell control | 256 × 1 | 3.926 | 15.086 |

The runner tested each layout on five small shapes. It checked all 396 screen outputs against the independent Blood oracle. For the fresh comparison it also checked all 35 [preflight outputs](results/quiet/checks.csv), including 1 × 1, 1 × 9, 7 × 1, 17 × 30, 35 × 131 and both full grids. Every timed output is exported and checked, including both halo rows and columns.

## Experiment 2 · Aligning the rows

The compact fields have a one-cell halo on either side. An interior width of 8192 floats therefore has a row stride of 8194 floats. This shifts the start of successive rows relative to a vector or cache-line boundary. The aligned layouts round the physical pitch up to a multiple of 32 floats and position the first interior column 32 floats from the row start. The left halo is at offset 31. All interior rows now start on 128-byte boundaries.

Blood copies the original padded rows into this layout once. The GPU runs every requested call. Blood copies out only the original logical rectangle and its halo. The raw input, output contract, precision, work and Taichi code are unchanged. The internal layouts differ. The measurements support a benefit from this layout and the associated aligned loads and stores. They do not isolate a particular hardware transaction or cache effect.

- `pad4` and `pad8` compute four and eight contiguous outputs per thread. Both use 256 × 1 groups. Widths with a partial final vector use a scalar tail.
- `padScatter` issues the same four atomic adds as the compact scatter and uses the same 32 × 8 groups. Both scatter variants contribute to halo cells and preserve earlier calls.
- The extra space for both fields is about 1.94 MiB at 4096 × 8192 and 3.88 MiB at 8192 × 16384. The [transfer table](results/aligned/transfers.md) includes row packing in setup and unpacking in export. These costs are outside warm time. The [memory table](results/aligned/memory.md) includes staging and runtime overhead.
- The aligned run includes its own Taichi reference and compact Blood control. Twelve rounds use a balanced four-way order for gather and all six orders twice for scatter. The aligned runner checked 49 preflight outputs and all 216 timed outputs. The original 28 gather preflights were repeated when extending this run to scatter and the sustained case.

## Shared protocol

The [original M5 protocol](M5.md#method) applies. The reference uses the [pinned Taichi source](comparison/SOURCES), Taichi 1.7.4, the Metal backend with fallback disabled, and the same seeded f32 bytes and zero halo. The upstream stock loop accesses invalid neighbors without this adaptation. Gather reads the center, left, right and lower cell in that order. Scatter accumulates without reset. All values are exact dyadic fractions and the tolerance is zero.

Each method runs in its own fresh process. One complete warm batch precedes each measured batch. GPU fields remain resident. Timing includes encoding, dispatch and the final wait. Startup, compilation, input transfer, output export and validation are excluded. The short batch has ten calls. The sustained gather has 100. Measured and warm batches have the same length. See the [raw samples](results/quiet/samples.csv) for the separate process phases.

The runner checks the last one-second CPU idle interval from macOS top and a GPU activity snapshot from the M5 driver before each round. It waits for at least 75% CPU idle and at most 10% GPU use. The [log](results/quiet/load.csv) retains failed checks too. The gate observes starting conditions only. Other activity can start during a round. Neither this gate nor the [host snapshots](results/quiet/host.txt) guarantee exclusive device use. No completed round is removed based on its timing.

In the compact run, gather rotates through all six orders of Taichi, gather4 and tall4 twice. Scatter alternates which implementation runs first. The median speedup uses paired Taichi time divided by native time. Quartiles are the medians of the lower and upper six observations. These describe dispersion, not a confidence interval. Absolute times are separate medians and their ratio can differ from the paired estimate.

## Verification and limits

- All 372 timed process outputs across both comparisons matched the independent oracle exactly, halo included. All six Blood tests passed. The aligned four- and eight-cell paths also passed six small signed fixtures per path.
- In the compact run the load gate timed out once, after 22 rounds. The runner restarted from the last complete round without replacing any observations. In the aligned run I extended the comparison after the two short gathers, reran preflight and appended the sustained and scatter cases.
- [Compact samples](results/quiet/samples.csv) · [Compact checks](results/quiet/checks.csv) · [Compact load](results/quiet/load.csv) · [Compact host](results/quiet/host.txt)
- [Aligned samples](results/aligned/samples.csv) · [Aligned checks](results/aligned/checks.csv) · [Initial aligned checks](results/aligned/initial-checks.csv) · [Aligned load](results/aligned/load.csv) · [Aligned host](results/aligned/host.txt)
