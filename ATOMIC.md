# M5 Metal · direct atomic scatter

[Paired results](results/atomic/tables.md) · [Screen](results/atomic/search/table.md) · [Host](results/atomic/host.txt) · [Build and replay](README.md#direct-atomic-scatter-on-the-largest-grid) · [Implementation choices](DECISIONS.md#direct-atomic-scatter)

**Yes. The original four-atomic scatter beat Taichi Metal on the M5 at 8192 × 16384.** Use `m5.open(rows,cols,"padScatter_1024_1")`. The existing [aligned shader](aligned.metal) and the order of its four adds stayed unchanged. Only the threadgroup changed from 64 × 4 to 1024 × 1.

| Method | Warm ms/step | Gcell/s | Paired speedup [Q1–Q3] | Wins vs Taichi |
|:--|--:|--:|--:|--:|
| Taichi Metal | 14.22 | 9.44 | — | — |
| Aligned 64 × 4 | 14.67 | 9.15 | 0.97× [0.94–0.97] | 0/12 |
| **Aligned 1024 × 1** | **13.50** | **9.94** | **1.05× [1.02–1.05]** | **11/12** |
| Compact, sides first 1024 × 1 | 13.77 | 9.74 | 1.03× [1.02–1.04] | 12/12 |

![Paired speedups for direct atomic scatter](results/atomic/metal.svg)

**What the comparison isolates.** The winning layout reduced median paired step time by 4.97% against Taichi and 7.74% against the old aligned layout. It beat the latter in all 12 rounds. One threadgroup now covers 1024 consecutive sources in a single row. Group width, height and total thread count change together. These tests do not isolate a particular cache or occupancy effect. The compact alternative won every Taichi pair, though the aligned winner was faster in nine of their twelve head-to-head pairs. The one aligned loss took 14.38 ms. All [48 samples](results/atomic/samples.csv) are included.

**Limits.** This is warm performance for one grid on one M5. The first synchronized call was slower at 26.79 ms versus 21.09 ms for Taichi. Whole-worker time was 560 ms versus 752 ms, including different runtime startup costs. [Peak process footprint](results/atomic/memory.md) was 26.72% lower at 1,582 MiB, while peak RSS was 40.35% higher at 1,561 MiB. These process counters overlap and do not measure device allocation alone. The 1024-thread pipeline ran on this M5. Check device and pipeline limits on other GPUs.

## Work per call

On 8192 × 16384, each of 134,217,728 interior sources reads one f32 and issues four separate relaxed device-scope f32 atomic adds. The destinations are self, left, right and below. That makes **536,870,912 atomic adds per full dispatch**. One warm or timed batch uses ten dispatches. The output starts at zero once and retains all previous updates. All source schedules keep a full-grid boundary between calls. They use neither partial sums nor a destination-owned rewrite.

The [reference](NOTICE.md) runs the actual pinned scatter loop through Taichi 1.7.4 Metal with fallback disabled. The unchanged [adapter](comparison/adapter.py) adds a one-cell halo, limits sources to the interior and supplies the same seeded input. This avoids illegal accesses in the stock benchmark. Taichi and Blood consume the same f32 input, and use one host compute thread each. The physical layout can differ. Both retain the complete logical halo.

## What changed

- `scatter` is compact and `padScatter` aligns the first interior cell of each row to 128 bytes. Both use the upstream destination order. The prior direct winner `padScatter_64_4` serves as a paired control.
- `atDown` issues below first. `atSides` issues left and right first. Each destination still receives a separate update. The `atTight` variants repeat those tests with compact rows.
- `atV2` and `atV4` load two or four adjacent rows in one column before issuing all four atomics for each source in upstream order. Each lane handles the next column. A separate loop handles incomplete tiles.
- `atStride2`, `atStride4` and `atStride16` cap the launch height and advance through rows at that stride. `atCompact4` tests the four-row schedule with compact pitch. These variants change how many threads can run at once.

[Offline compiler inspection](results/atomic/air-counts.txt) used `xcrun metal -fno-fast-math -S -emit-llvm` on the three device files. Each source path has four calls to `air.atomic.global.add.f32`. Each vertical template has eight static sites across two mutually exclusive loops. This inspection checks intermediate code. It is not a hardware counter. The [Blood driver](metal.blood) compiles MSL at runtime.

## Selection and timing

The initial [60-configuration pilot](results/atomic/pilot/search.csv) ran in three rotated passes. Its [start checks](results/atomic/pilot/load.csv) allowed brief gaps in other work, and timing varied widely. The four-row prefetch at 512 × 1 had the lowest pilot median of 13.87 ms. The expanded screen repeats all 60 and adds the compact order variants and groups of 1024 × 1, 256 × 2 and 512 × 2. Suffixes denote threadgroup width and height. Each configuration gets two warmup calls and five timed calls per pass. The screen is only used for selection.

In the [expanded screen](results/atomic/search/search.csv), the two lowest medians were 13.50 ms for aligned 1024 × 1 and 13.71 ms for compact sides-first 1024 × 1. Both advanced to confirmation. Vertical prefetch reached 14.10 ms at best. Limiting active rows to 2, 4 or 16 cost at least 28.13 ms per step. This lost throughput despite fewer threads launched. The earlier [destination-owned result](SCATTER.md) belongs to a different study.

**Starting load.** A periodic GPU spike coincided with every fifth [four-second check](results/atomic/search/wait-4s.csv). Before launching the [expanded screen](results/atomic/search/before-launch.csv) and [confirmation](results/atomic/before-launch.csv), I waited for five consecutive GPU readings ≤10% at three-second intervals. The usual Blood gate then required ≥75% CPU idle and ≤10% GPU use before each block. It admitted 27 [screen blocks](results/atomic/search/load.csv) and rejected 56 checks. For [confirmation](results/atomic/load.csv), it rejected eight checks and admitted 12 rounds. CPU idle ranged from 85.87% to 95.40% with a median of 94.13%. GPU use ranged from 0% to 9% with a median of 8%. The gate cannot rule out activity within a round. No other session was suspended.

**Verification.** The [signed demo](m5study.blood) compared all twelve kernels with serial Blood scatter on eight grids, including nonzero halo sentinels and retained output across batches. The expanded screen checked 756 small and 324 large results. [Preflight](results/atomic/checks.csv) checked all four finalists on five small shapes and the full grid. Every timed output matched the independent oracle exactly across 134,266,884 cells including the halo. Seed 7219 gives exact multiples of 1/4096, so all 20 calls accumulate without rounding ambiguity. Other f32 data can depend on atomic arrival order.

The confirmation uses fresh workers in a balanced four-way order. Each method appears three times per position over 12 rounds. Every worker synchronizes after the first call, after ten warmup calls and after ten timed calls. Time includes dispatch and completion. Compilation, buffer preparation and readback are separate in [the phase table](results/atomic/transfers.md). Blood encodes each timed batch in one command buffer. Taichi manages its own submissions.

Time per step is the median batch time divided by ten. Speedup is the median of paired Taichi/native times. The bracketed interval shows the middle half of the pairs. Logical bandwidth counts four bytes of input and four eight-byte read-modify-writes per source. Cache reuse makes the 36-byte estimate distinct from measured DRAM traffic.
