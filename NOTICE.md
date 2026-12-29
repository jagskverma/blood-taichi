# Third-party notices

The Taichi developers distribute [Taichi](https://github.com/taichi-dev/taichi/tree/ba0e81dce559fb63a5958bf82feb1d00c55c02fe) under the [Apache License, Version 2.0](comparison/upstream/LICENSE). The pinned tree contains no separate NOTICE file. The selected source files have no additional license headers.

[Source manifest](comparison/SOURCES) lists Git blob IDs for the unmodified benchmark, driver, support files and license in `comparison/upstream/`. The vendored subset omits unrelated benchmark plans. It is source evidence and a kernel dependency for the comparison, not a standalone copy of the full suite.

`comparison/adapter.py` creates a modified copy of the stencil under `build/padded.py` with a modification header. It enlarges each dimension by two and limits the dense field loop to the original logical rectangle. The runtime substitutes seeded input and a measurement callback. The Blood implementation follows the stencil in that benchmark. See [decisions](DECISIONS.md).

Python packages are installed locally only for the optional comparison. The pinned dependency list is in [requirements.txt](comparison/requirements.txt). Their installed distributions retain their own license files. No package binaries are needed to run the Blood demo.
