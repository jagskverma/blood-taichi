# M5 Metal · 1024 × 1 threadgroups

[All timings](results/groups/tables.md) · [Effect of changing the group](results/groups/changes.md) · [Memory](results/groups/memory.md) · [Worker phases](results/groups/transfers.md) · [Replay](README.md#compare-metal-threadgroups)

**1024 × 1 improved all three paths on both large grids.** Use `pad4_1024_1` for gather, `owner4_1024_1` for the fastest dense scatter and `padScatter_1024_1` when the original four atomic adds are required. Each of these choices beat Taichi in all 20 rounds on each grid. The default dispatch settings remain unchanged for other users and device sizes.

| Grid | Path | Taichi ms | Control ms | 1024 × 1 ms | Speedup vs Taichi [Q1–Q3] | vs control |
|:--|:--|--:|--:|--:|--:|--:|
| 4096 × 8192 | Four-column gather | 2.59 | 2.21 | **2.13** | 1.22× [1.19–1.23] | 1.04× |
| 4096 × 8192 | Destination-owned scatter | 3.87 | 3.29 | **3.22** | 1.20× [1.20–1.21] | 1.02× |
| 4096 × 8192 | Direct atomic scatter | 3.87 | 3.44 | **3.34** | 1.16× [1.15–1.16] | 1.02× |
| 8192 × 16384 | Four-column gather | 10.26 | 8.75 | **8.36** | 1.23× [1.22–1.23] | 1.05× |
| 8192 × 16384 | Destination-owned scatter | 14.09 | 13.08 | **12.81** | 1.10× [1.09–1.10] | 1.02× |
| 8192 × 16384 | Direct atomic scatter | 14.09 | 14.34 | **13.31** | 1.06× [1.03–1.06] | 1.08× |

![Benchmark results for control and 1024-thread groups](results/groups/metal.svg)

**Where it helped most.** On 8192 × 16384, direct atomic scatter went from losing every pair against Taichi to winning every pair. Destination ownership still had the lowest median scatter time. Both gather shaders benefited. The eight-column variant reached 2.16 and 8.48 ms, slightly behind the four-column version. It beat Taichi in 19/20 and 20/20 pairs respectively. See [all eight paired changes](results/groups/changes.md) for the separate comparisons against each shader’s previous dispatch.

**Limits.** These are warm results on one M5. For the largest grid, the first synchronized calls took 25.87 ms for four-column gather and 30.02 ms for destination-owned scatter. Taichi took 16.07 and 21.15 ms respectively. Peak process footprint was about 26.7% lower for the native workers, while peak RSS was about 40.4% higher. The two counters overlap. Neither measures GPU memory alone. Verify the device and pipeline limits before using 1024 threads on another GPU.

## What changed

The [Blood runner](groups.blood) sets the threadgroup shape in the pipeline name. For example, `m5.open(rows,cols,"pad4_1024_1")` runs the existing four-column gather kernel with 1024 threads in one row. Each pair uses the same shader, arithmetic, input, alignment and buffers. The number of threads and the group geometry change together.

| Path | Control | Candidate | Work per thread |
|:--|:--|:--|:--|
| Gather, four columns | pad4_256_1 | pad4_1024_1 | Overwrite four destinations |
| Gather, eight columns | pad8_256_1 | pad8_1024_1 | Overwrite eight destinations |
| Destination-owned scatter | owner4_128_2 | owner4_1024_1 | Accumulate into four destinations, including edge spills where needed |
| Direct atomic scatter | padScatter_64_4 | padScatter_1024_1 | Add one source to four destinations with four device atomics |

The [gather and atomic shaders](aligned.metal) use self, left, right and below. The [ownership shader](scatter.metal) visits the incoming contributions from above, left, self and right. It also updates the two side strips and bottom halo. This is a dense fixed-offset implementation of the same scatter output. Only direct scatter retains the source-by-source atomic algorithm.

## Protocol

The [M5 host](results/groups/host.txt) ran Taichi 1.7.4 on its Metal backend with CPU fallback and fast math disabled. The [pinned upstream code](NOTICE.md) has out-of-bounds accesses at the edges. The [adapter](comparison/adapter.py) adds a one-cell halo, runs only interior sources and replaces input generation and timing. It keeps the original loop body and repeat count. A single host compute thread drives each backend. The two scatter variants share one Taichi scatter observation per round. Gather has its own Taichi reference.

Before launch, the [GPU sampler](results/groups/before-launch.csv) waited for five consecutive readings at or below 10%, three seconds apart. The [round gate](results/groups/load.csv) rejected 474 checks and admitted 80 rounds. Median CPU idle was 95.56% with a minimum of 83.28%. Median GPU use was 0% with a maximum of 7%. The runner resumed from complete rounds after busy-host stops. These are pre-round readings. They cannot exclude other activity within a round. All [400 timed samples](results/groups/samples.csv) remain in the results.

For each grid and operation, every round runs five separate processes in sequence. The five rotations and their reverses repeat twice. This gives every method four visits per position and puts each ordered pair next to each other four times. Each worker executes ten warmup calls and ten timed calls. It synchronizes after the first, tenth and twentieth call. Setup, compilation and output export are outside the timed interval. Blood encodes ten dispatches per timed command buffer. Taichi controls its own submissions. The timings include host dispatch and the wait for completion.

All 70 preflight and 400 timed results matched exactly. The [preflight](results/groups/checks.csv) covers five small shapes including single rows, single columns and incomplete groups, plus both large grids. All methods consume identical seeded f32 input. Values are multiples of 1/4096. The Blood oracle checks every cell and the complete halo after three preflight calls or twenty calls in a timed worker. Gather overwrites its output. Scatter starts at zero once and keeps all contributions. General floating-point data may round differently when atomic order changes.

Median step time is the median synchronized batch divided by ten. Speedups are medians of within-round ratios. Brackets give the medians of the lower and upper halves. Wins count strict improvements. Logical bandwidth uses 20 bytes per gather and 36 per scatter. This counts the original stencil work. It does not measure DRAM traffic.
