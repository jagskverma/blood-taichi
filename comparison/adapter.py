"""CPU and Metal field adapter for the pinned Taichi microbenchmark. Run from taichi/."""
from time import perf_counter_ns as now
start = now()
import importlib.util
from pathlib import Path
import resource
import os
os.environ["HOME"] = str(Path("build").resolve())
import sys
import types

import numpy as np
import taichi as ti

# Skip package __init__ which imports every unrelated microbenchmark.
root = Path(__file__).resolve().parent / 'upstream/benchmarks/microbenchmarks'
package = types.ModuleType("microbenchmarks")
package.__path__ = [str(root)]
sys.modules[package.__name__] = package
from microbenchmarks import stencil2d as stock
from microbenchmarks._metric import end2end_executor


def probe(scatter):
    ti.init(arch=ti.cpu, cpu_max_num_threads=1, debug=True, offline_cache=False)
    try:
        stock.stencil_2d_default("arm64", 10, scatter, False, ti.field, ti.f32,
                                 (128, 128), end2end_executor)
    except ti.TaichiAssertionError as error:
        if "accessing field" not in str(error).lower():
            raise
        print("Expected bounds failure", "scatter" if scatter else "gather", error)
        return
    raise RuntimeError("Did not detect the expected invalid access")


def adapted():
    # Materialize source for Taichi's AST inspector. Allocation is
    # extended by a halo. Keep both the loop body and repeat scaling.
    code = (root / "stencil2d.py").read_text()
    before = "        for I in ti.grouped(x):"
    assert code.count(before) == 3
    code = code.replace(before,
        "        for I in ti.grouped(ti.ndrange((1, num_elements_2d[0]+1), "
        "(1, num_elements_2d[1]+1))):", 1)
    assert code.count("shape=num_elements_2d)") == 2
    code = code.replace("shape=num_elements_2d)", "shape=(num_elements_2d[0]+2, num_elements_2d[1]+2))")
    path = Path("build/padded.py")
    path.write_text("# Modified for a one-cell halo. See comparison/adapter.py.\n" + code)
    spec = importlib.util.spec_from_file_location("padded", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def run(mode, op, rows, cols, threads, steps, gpu=0):
    module = adapted()
    imported = now()
    if mode in ("stress", "preflight"):
        import ctypes
        libc = ctypes.CDLL(None)
        usage = (ctypes.c_uint64 * 64)()
    arch = ti.metal if gpu else ti.cpu
    ti.init(arch=arch, cpu_max_num_threads=threads, offline_cache=False,
            enable_fallback=False, fast_math=False)
    if ti.cfg.arch != arch:
        raise RuntimeError(f"Expected {arch}, got {ti.cfg.arch}")
    timed = mode in ("bench", "stress")
    if mode not in ("check", "preflight", "bench", "stress"):
        raise ValueError(mode)
    ready = now()
    shape = (rows+2, cols+2)
    source = np.fromfile("build/input.bin", dtype="<f4").reshape(shape)
    loaded = now()

    def fill(x, dtype, container):
        x.from_numpy(source)
        ti.sync()
    module.fill_random = fill

    def metric(repeat, kernel, y, x):
        ti.sync()
        # Sample the compiler counter only in the independent preflight.
        profile = mode == "check"
        if profile:
            counter = ti.lang.impl.get_runtime().prog.get_total_compilation_time
            before = counter()
        transferred = now()
        extended = (rows, cols, op, steps) in ((2161, 3841, "scatter", 100),
                                                (4096, 8192, "gather", 100))
        if mode == "bench" or (mode == "stress" and not extended):
            assert steps == repeat
        for _ in range(steps):
            kernel(y, x)
            if _ == 0:
                ti.sync()
                first = now()
                if profile:
                    compiled = counter()
        ti.sync()
        warm = now()
        if timed:
            for _ in range(steps):
                kernel(y, x)
            ti.sync()
        end = now()
        peak = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
        if mode in ("stress", "preflight"):
            if libc.proc_pid_rusage(os.getpid(), 6, ctypes.byref(usage)) != 0:
                raise RuntimeError("proc_pid_rusage failed")
        y.to_numpy().tofile("build/output.bin")
        ti.sync()
        exported = now()
        if mode in ("stress", "preflight"):
            Path("build/footprint").write_text(str(usage[30]))
        if profile:
            fresh = rows == cols == threads == 1 and op == "gather"
            with open("results/jit.csv", "w" if fresh else "a") as samples:
                if fresh:
                    print("rows,cols,op,threads,setup_compile_s,stencil_compile_s,first_call_ns,"
                          "other_compile_s", file=samples)
                print(rows, cols, op, threads, before, compiled-before,
                      first-transferred, counter()-compiled, sep=",", file=samples)
        Path("build/stats").write_text(",".join(map(str, [
            imported-start, ready-imported, loaded-ready, transferred-loaded,
            first-transferred, warm-first, end-warm, peak, exported-end])))

    module.stencil_2d_default("metal" if gpu else "arm64", 10, op == "scatter", False,
                              ti.field, ti.f32, (rows*4, cols*2), metric)


if __name__ == "__main__":
    if sys.argv[1] == "probe":
        probe(sys.argv[2] == "scatter")
    else:
        run(*sys.argv[1:3], *map(int, sys.argv[3:]))
    import gc
    gc.collect()
    ti.reset()
    gc.collect()
