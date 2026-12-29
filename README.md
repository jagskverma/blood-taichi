# Taichi 2D stencil in Blood

A reusable CPU and Metal stencil for row-major f32 grids. Blood implements the CPU kernels, Metal host, tests, benchmark runner and report generator. The GPU kernels use Metal Shading Language. Only the optional reference comparison requires Python and Taichi.

## Latest M5 results

At 8192 × 16384, the 1024 × 1 threadgroup reached **8.36 ms for gather**, **12.81 ms for destination-owned scatter** and **13.31 ms for direct atomic scatter**. The respective paired speedups over Taichi Metal were 1.23×, 1.10× and 1.06×. These are warm medians from 20 balanced rounds per case. All three also won on 4096 × 8192.

[Full comparison and chart](GROUPS.md) · [Build and run](#build-and-run) · [Replay the comparison](#compare-metal-threadgroups) · [Raw samples](results/groups/samples.csv)

## Earlier studies and references

[Direct atomic scatter](ATOMIC.md) · [Large-grid scatter](SCATTER.md) · [Low-load Metal comparison](QUIET.md) · [M5 Metal and CPU stress tests](M5.md) · [Original CPU study](REPORT.md) · [All tables](results/tables.md) · [Implementation decisions](DECISIONS.md) · [Third-party notices](NOTICE.md)

## Build and run

From this directory on Apple Silicon macOS with Blood 0.0.25 (store e480e909) on PATH, run the following commands.

```sh
mkdir -p build results
blood --db build/db build demo.main --release --opt 3 -o build/stencil
./build/stencil
BLOOD_THREADS=4 blood --db build/db test --release
```

The demo prints the response to an impulse at row 2, column 3. Expect ones at (1,3), (2,2), (2,3) and (2,4). The rest are zero. The executable links macOS system libraries including Metal and Foundation. The CPU demo does not launch GPU work. Use the explicit demo entry above. The manifest entry supports FFI in the separate benchmark executable.

## Use the grid

Copy [grid.blood](grid.blood) into a Blood package. Allocate two separate buffers. Each contains `(rows+2)*(cols+2)` floats with pitch `cols+2`. Use positive dimensions. Place logical data at rows 1 through rows and columns 1 through cols. Leave the one-cell input halo zero.

```blood
let x=Vec.filled(grid.length(rows,cols),0.0f32)
let y=x.clone()
x[cols+3]=1.0
grid.split(x,mut y,rows,cols)
```

- `grid.plain`, `grid.split` and `grid.parallel` use the same arguments. Parallel needs a task provider as in [demo.blood](demo.blood). Set BLOOD_THREADS to choose the worker limit.
- `grid.tiled(x,mut y,rows,cols,32,128,[])` visits all tiles. For a mask, provide one u8 per tile in row-major order, zero for inactive. Clear inactive input cells first. Inactive output cells retain their previous values.
- Gather overwrites each active output cell with center + left + right + below. It leaves the output halo untouched. No normalization or feedback occurs.
- `grid.scatter(x,mut y,rows,cols)` adds each input into the same four relative destinations. It writes into the halo and retains prior sums. Use `grid.parallel_scatter` with the same task provider as parallel gather for two race-free row passes. Clear the entire destination before a new independent scatter. If a scatter result becomes a new input, zero its halo first.

## Run on Metal

Use a recent Apple Silicon Mac with access to a Metal GPU. From this directory, build the Blood runner and test all four Metal paths against the oracle. Keep [stencil.metal](stencil.metal) in the working directory. No Python installation is needed for this demo.

```sh
mkdir -p build results/m5
blood --db build/db build lab.main --release --opt 3 -o build/lab
./build/lab metal-demo
```

The [Metal host](metal.blood) exposes `open`, `prepare`, `batch`, `read` and `close`. Prepare uploads one padded source and clears the destination. Batch submits the requested number of calls and waits for completion. Read copies back the full result. The `gather` and `scatter` pipelines use one cell per thread. For gather, `row` uses wider threadgroups and `gather4` also processes four adjacent cells per thread.

## Reproduce the M5 comparison

Use the installed .venv or the environment setup commands below. Run one study at a time. The M5 command validates both backends before timing. It writes only to build and results/m5. The large cases need several GiB of free memory and temporary disk space. Expect multiple minutes on the M5. Preserve results/m5 before repeating a run if needed.

```sh
mkdir -p build results/m5
blood --db build/db build lab.main --release --opt 3 -o build/lab
blood --db build/db build report.main --release --opt 3 -o build/report
./build/lab m5 && ./build/report m5
./build/lab m5-tune && ./build/report m5-tune
```

Use `./build/lab m5-check` for just the main preflight. The report commands can regenerate tables and charts directly from the included samples without Python or a GPU. See the [M5 report](M5.md) for measured results and limits.

## Reproduce the original CPU study

Install uv and the same Blood version. Run commands from this directory. A single runner owns the scratch files under build. The commands replace the results in this directory. Copy results first if you want to retain the previous measurements.

```sh
mkdir -p build results
export UV_CACHE_DIR="$PWD/.cache/uv"
uv venv --python 3.11 .venv
uv pip sync comparison/requirements.txt
.venv/bin/python comparison/adapter.py probe gather > results/stock-gather.txt
.venv/bin/python comparison/adapter.py probe scatter > results/stock-scatter.txt
blood --db build/db build lab.main --release --opt 3 -o build/lab
blood --db build/db build report.main --release --opt 3 -o build/report
./build/lab bench && ./build/report
```

The stock probes require the expected bounds diagnostic to succeed. The lab runs a validation pass before collecting eight rounds of timings. To run only validation, use `./build/lab check`. To regenerate charts and tables from the included samples, build and run only `report.main`. This needs no Python. The report narrative records the original run.

[Raw trials](results/samples.csv) · [Validation](results/checks.csv) · [JIT counters](results/jit.csv) · [Startup and transfer times](results/phases.md) · [Environment](results/environment.txt) · [Pinned files](comparison/SOURCES)

## Large-grid Metal comparison under low starting load

Use the same build and Python environment as the M5 study. From this directory on the M5, run the following commands. The host needs direct Metal access and permission to run macOS top and ioreg. The screen is optional. It replaces the development timings. The confirmation uses the previously selected `tall4` shader independent of the screen.

```sh
mkdir -p build results/quiet
blood --db build/db build lab.main --release --opt 3 -o build/lab
blood --db build/db build report.main --release --opt 3 -o build/report
BLOOD_THREADS=1 ./build/lab screen
./build/lab quiet && ./build/report quiet
```

The quiet run replaces the checks, samples and load log in results/quiet. It waits for at least 75% CPU idle and at most 10% GPU use before each round. After 120 unsuccessful checks for one round it stops. Use `./build/lab quiet-resume && ./build/report quiet` to continue from the last complete round with the same build and machine. The report command alone regenerates tables and the chart from completed samples. Do not run two labs at once.

The follow-up tests a 128-byte-aligned internal row layout. It reads the same fixtures and uses the same starting-load checks. Keep both Metal source files in the working directory.

```sh
mkdir -p results/aligned
./build/lab aligned && ./build/report aligned
```

Use `./build/lab aligned-resume` after an interrupted aligned run. To choose a kernel in Blood, call `m5.open(rows,cols,name)`. Use `padScatter` for aligned scatter. Names for gather include `gather4`, `tall4`, `pad4` and `pad8`. The default group for these gather variants is 256 × 1 threads. The original scalar scatter variants use 32 × 8. An optional suffix gives group width and height, for example `tall4_64_4`.

## Large-grid scatter

The original ownership study used `m5.open(rows,cols,"owner4_128_2")`. For these grids the [latest comparison](GROUPS.md) favors `owner4_1024_1`. It retains the previous output and writes the halo. The later [direct study](ATOMIC.md) recommends `padScatter_1024_1` at 8192 × 16384.

Keep `stencil.metal`, `aligned.metal` and `scatter.metal` in this directory. Use the same M5 build environment and Metal access as above. The demo and optional development screen run without Python.

```sh
mkdir -p build results/scatter/search
blood --db build/db build lab.main --release --opt 3 -o build/lab
blood --db build/db build report.main --release --opt 3 -o build/report
BLOOD_THREADS=1 ./build/lab scatter-demo
BLOOD_THREADS=1 ./build/lab scatter-screen && ./build/report scatter-screen
```

The confirmation requires the optional Taichi environment above. It always runs the frozen [finalists](scatterstudy.blood) even if the screen is skipped. Save [prior results](results/scatter) before rerunning. The commands replace their respective datasets. Run one lab at a time.

```sh
BLOOD_THREADS=1 ./build/lab scatter && ./build/report scatter
```

After a busy-host stop in the screen, use `BLOOD_THREADS=1 ./build/lab scatter-screen-resume && ./build/report scatter-screen`. For confirmation, use `BLOOD_THREADS=1 ./build/lab scatter-resume && ./build/report scatter` with the same build. It rechecks correctness and skips complete rounds. Use `./build/report scatter` alone to regenerate the [tables](results/scatter/tables.md) and chart. See [the scatter report](SCATTER.md) for kernel selection and limits.

## Direct atomic scatter on the largest grid

For direct scatter at 8192 × 16384 on the M5, use `m5.open(rows,cols,"padScatter_1024_1")`. This uses [aligned.metal](aligned.metal) and the original four atomic adds in upstream order. The default group stays unchanged for other callers.

Use the same Apple Silicon environment as the [M5 study](#reproduce-the-m5-comparison). Run from this directory with `stencil.metal`, `aligned.metal` and `atomic.metal` present. Preserve [the recorded results](results/atomic) before repeating a run. Use only one lab at a time.

```sh
mkdir -p build results/atomic/search
blood --db build/db build lab.main --release --opt 3 -o build/lab
blood --db build/db build report.main --release --opt 3 -o build/report
BLOOD_THREADS=1 ./build/lab atomic-demo
BLOOD_THREADS=1 ./build/lab atomic-screen && ./build/report atomic-screen
BLOOD_THREADS=1 ./build/lab atomic && ./build/report atomic
```

The signed demo and optional 108-configuration screen work without Python. Confirmation needs the comparison environment. It runs the frozen [finalists](scatterstudy.blood) independently of the screen. For the recorded run I waited for five GPU readings ≤10% spaced three seconds apart before each launch. This extra pre-launch check is manual on replay. The Blood runner checks for ≥75% CPU idle and ≤10% GPU use before each large screening block and confirmation round. After a busy-host stop, resume the lab with `atomic-screen-resume` or `atomic-resume` on the same build. Use the matching report command once the run finishes. See [direct atomic results](ATOMIC.md).

## Compare Metal threadgroups

Use Blood 0.0.25 on an Apple Silicon Mac with Metal access. Run from the repository root. Keep `aligned.metal` and `scatter.metal` beside the Blood sources. To regenerate the [tables](results/groups/tables.md) and [threadgroup changes](results/groups/changes.md) from the recorded data, run the following commands. This step needs no Python environment.

```sh
mkdir -p build
blood --db build/db build report.main --release --opt 3 -o build/report
./build/report groups
```

To repeat the [M5 comparison](GROUPS.md), preserve results/groups before running. Prepare the optional reference environment with uv if needed. Use only one lab at a time. Allow several GiB of scratch space, direct GPU access and permission for macOS top and ioreg.

```sh
mkdir -p build results/groups
export UV_CACHE_DIR="$PWD/.cache/uv"
uv venv --python 3.11 .venv
uv pip sync comparison/requirements.txt
blood --db build/db build lab.main --release --opt 3 -o build/lab
BLOOD_THREADS=1 ./build/lab groups && ./build/report groups
```

For the recorded run, an external launch check waited for five consecutive GPU readings of at most 10%, three seconds apart. To match it, wait for a quiet GPU before starting the lab. The runner checks CPU idle ≥75% and GPU use ≤10% before each measured round. After a busy-host stop, resume on the same build with `BLOOD_THREADS=1 ./build/lab groups-resume && ./build/report groups`. It repeats the preflight and skips completed rounds.
