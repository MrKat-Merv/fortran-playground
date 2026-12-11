# heat2d — reference solution

A 2D heat-diffusion simulator: explicit finite differences (FTCS),
namelist config, PPM image output, tests, and an optional OpenMP path.

```
make test                     # 4 checks: conservation, leakage, bounds, agreement
make run                      # 200x200 plate, 4000 steps, frames in out/
make gif                      # needs ffmpeg -> heat.gif
./build/heat2d config/insulated.nml
./build/heat2d config/unstable.nml      # watch it blow up
make clean && make MODE=fast && ./build/heat2d --loops
make clean && make MODE=fast OMP=1 && OMP_NUM_THREADS=4 ./build/heat2d --loops
```

With fpm instead of make: `fpm test`, `fpm run -- config/default.nml`.

| File | What it teaches |
| --- | --- |
| `src/kinds.f90` | one place to choose precision |
| `src/config.f90` | namelist input, error handling with iostat/iomsg, `error stop` |
| `src/grid.f90` | derived type with an allocatable component, custom bounds `0:nx+1`, column-major loops |
| `src/solver.f90` | whole-array vs loop stencil, assumed-shape arrays with lower bound, OpenMP directives |
| `src/output.f90` | stream (raw binary) I/O, deferred-length strings, a pure function |
| `app/main.f90` | command-line args, `system_clock` timing, `merge`, `execute_command_line` |
| `test/test_heat.f90` | testing physics invariants instead of exact numbers |
| `scripts/heat.py` | the same thing in Python, to feel the speed difference |
