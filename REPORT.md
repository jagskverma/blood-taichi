# CPU stencil results on Apple M5

For the later Metal and ten-worker CPU comparisons, see the [M5 results](M5.md).

**Four-thread Blood gather took 5.23 ms per step at 4096 × 8192. Adapted Taichi took 11.56 ms.** The median paired speedup was 2.24×. Single-thread split gather reached 2.19×. Neither result generalizes to scatter.

The stock field kernel failed bounds checking in both directions. All timings below use the same one-cell halo and logical domain. [All 40 cases with variability](results/tables.md) · [Raw trials](results/samples.csv) · [Phase times](results/phases.md) · [Reproduce](README.md)

![Paired speedup by grid and variant](results/speed.svg)

## Where each variant helps

The table shows four-thread gather. Each time is the median of eight batches divided by the number of steps. Ratios use the median of paired trials, so they can differ from ratios of column medians. Brackets give the middle half of the paired measurements.

| Logical grid | Two fields¹ | Taichi µs | Blood µs | Speedup | Blood Gcell/s | Logical GB/s |
|:--|--:|--:|--:|--:|--:|--:|
| 32 × 64 | 16 KiB | 21.55 | 3.40 | 6.18× [5.64–9.40] | 0.60 | 12.05 |
| 128 × 256 | 256 KiB | 34.74 | 11.94 | 2.90× [2.45–3.36] | 2.74 | 54.89 |
| 512 × 1024 | 4 MiB | 231.36 | 122.29 | 1.93× [1.62–2.17] | 4.29 | 85.74 |
| 2048 × 4096 | 64 MiB | 2917.01 | 1327.45 | 2.20× [2.10–2.51] | 6.32 | 126.39 |
| 4096 × 8192 | 256 MiB | 11561.84 | 5228.52 | 2.24× [2.10–2.33] | 6.42 | 128.35 |

¹ Logical x and y combined, without halos. The first four rows are upstream sizes. The fifth extends the working set into a larger memory regime. Cache residency was not measured.

- **Small grids.** Use one thread for 32 × 64. Tiled Blood took 0.79 µs and split took 0.87 µs. Parallel took 3.40 µs. Dispatch costs matter at this scale. Taichi's warm path includes Python calls into the compiled kernel.
- **Tiling.** At 512 × 1024, tiled gather took 385 µs versus 435 µs for split. At 4096 × 8192, tiling took 17.85 ms versus 14.38 ms for split. The 32 × 128 tile is one tested choice. Split combines boundary handling and SIMD, so this comparison cannot isolate either effect.
- **Regressions.** At 512 × 1024, plain gather reached 0.64× Taichi and scatter reached 0.88×. The paired scatter intervals at 2048 × 4096 and 4096 × 8192 reach or include parity. On the largest grid scatter took 110.63 ms for Blood and 109.01 ms for Taichi. There is no consistent large-grid scatter advantage.

## Memory and startup

![Peak resident memory across working sets](results/memory.svg)

At 4096 × 8192, single-thread split peaked at 258.30 MiB versus 491.55 MiB for Taichi, a **47.45% reduction in process peak RSS**. Four-thread gather peaked at 258.51 versus 491.80 MiB, down 47.44%. Both algorithms need the same two padded grids, about 256.19 MiB together. Taichi also holds the NumPy input during measurement, about 128.09 MiB, and includes Python, LLVM, compiled code and runtime allocation. Blood reads directly into x. The RSS difference cannot be attributed to a smaller stencil representation.

Each trial runs in a fresh process. Darwin getrusage(RUSAGE_SELF) gives the high-water mark in bytes. Both workers sample after the synchronized batch and before exporting y. This includes setup and warmup and excludes parent buffers, output conversion, file write and shutdown. Reduction is 100 × (1 − median Blood peak / median Taichi peak).

[Phase measurements](results/phases.md) separate imports and adapter loading, initialization, input read, setup and upload, first invocation, remaining warmup, timed batch, export and whole child lifetime. Process lifetime includes interpreter launch and teardown. For 4096 × 8192 one-thread gather, Taichi imports took 142.51 ms, init 48.77 ms, setup 71.81 ms, first invocation 63.39 ms and export 64.91 ms. The [separate validation pass](results/jit.csv) measured 21.19 ms of Taichi stencil compilation for that case via the runtime's cumulative compilation counter. This is one observation within a cold call. Setup and export can compile transfer kernels too. Blood is compiled ahead of time. [Build times](results/environment.txt) are outside all execution samples.

## What ran

- **Pinned benchmark.** [taichi-dev/taichi at ba0e81d](https://github.com/taichi-dev/taichi/blob/ba0e81dce559fb63a5958bf82feb1d00c55c02fe/benchmarks/microbenchmarks/stencil2d.py) with [driver](comparison/upstream/benchmarks/run.py), [suite](comparison/upstream/benchmarks/suite_microbenchmarks.py), [plan](comparison/upstream/benchmarks/microbenchmarks/_plan.py), [metrics](comparison/upstream/benchmarks/microbenchmarks/_metric.py) and [repeat scaling](comparison/upstream/benchmarks/microbenchmarks/_utils.py). The suite enables CUDA. For this CPU study the adapter calls the dense field function directly on arm64. The installed Taichi 1.7.4 runtime is a separate release from the benchmark source revision.
- **Stock probe.** The unmodified dense function, random fill and end-to-end executor ran with [bounds checking](https://docs.taichi-lang.org/docs/debugging) on a 32 × 64 CPU field. Both [gather](results/stock-gather.txt) and [scatter](results/stock-scatter.txt) failed at (0, −1) during warmup. The offsets also cross the right and bottom edges. There is no valid stock timing.
- **Matched adaptation.** The [adapter](comparison/adapter.py) edits only the two allocation shapes and dense field loop header in a temporary copy. It uses grouped ndrange over rows 1 through R and columns 1 through C. This can change code generation versus a structural field loop. The upstream Taichi loop body and offsets (0,0), (0,−1), (0,1), (1,0) are unchanged. Both use row-major f32, zero input halo and zero-initialized output. Gather overwrites. Scatter adds into the halo too, with no reset between calls or batches. Input is immutable. Neither implementation swaps fields.
- **Inputs and checks.** Blood generates one little-endian padded binary file per paired group. Starting at 7219, update the state by multiplying by 48271 modulo 2147483647. Each interior value is (state mod 4096) / 4096. The integer numerator of any sum is at most 200 × 4 × 4095, below 2²⁴. Thus f32 represents every intermediate exactly. Absolute and relative tolerances are both zero. This controlled fixture does not test arbitrary rounding or exceptional floats.
- **Oracle.** [Blood tests](verify.blood) reverse the traversal. For gather each source contributes to center, left, right and above inside the domain. For scatter each destination reads center, left, right and above, then scales by total calls. All eight methods passed [96 preflight cases](results/checks.csv), three calls each, including 1 × 1, single-axis grids, odd sizes and all benchmark shapes. Every timed output was exported and checked against the same oracle, including every halo cell. All 320 samples passed. Preflight timing columns are diagnostic only.
- **Trials.** AOT Blood 0.0.25 and Taichi 1.7.4 ran on the same [M5 host](results/environment.txt). Each method ran once per round and occupied every order position once. Size order rotated too. Blood workers use one or four pool slots and check the width. Taichi uses the same CPU thread cap. Scatter is serial. No CPU pinning, frequency control or isolation from other host work. Eight repeated trials describe observed dispersion. The quartiles are medians of the lower and upper four observations, not confidence limits.
- **Timing.** With the CPU repeat rule, each batch has 100 calls through 4 MiB and 10 above. Each process performs one full warmup and one measured batch. The first warm call is measured separately. Blood waits for each parallel join. Taichi synchronizes at batch boundaries. Warm wall time includes dispatch. No profiler-only or GPU results enter these comparisons.
- **Rates.** One update is one visited logical cell. Effective bandwidth multiplies that rate by 20 bytes for gather (four reads and a write), or 36 bytes for scatter (one input read and four output read/write pairs). This is logical work. Cache reuse, skipped zero reads, atomics and write allocation make physical bus traffic different.

[Scope and language exceptions](DECISIONS.md) · [License and attribution](NOTICE.md)
