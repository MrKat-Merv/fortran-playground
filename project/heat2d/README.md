# heat2d — your build

Build your own heat simulator here, milestone by milestone. A finished,
tested version lives in `../heat2d-reference/`. Try each milestone yourself
first; open the reference only when stuck, or afterwards to compare.

## The physics in one paragraph

Heat spreads from hot to cold. On a grid, each cell's next temperature is
its current temperature plus a bit of the difference with its four
neighbours:

    u_new(i,j) = u(i,j) + cx*(u(i+1,j) - 2u(i,j) + u(i-1,j))
                        + cy*(u(i,j+1) - 2u(i,j) + u(i,j-1))

    cx = alpha*dt/dx**2,  cy = alpha*dt/dy**2

It only works if `alpha*dt*(1/dx**2 + 1/dy**2) <= 0.5`. Break that rule and
the simulation explodes (milestone 6 shows you how).

## Milestones

Commit after each one (`git commit -m "heat2d: M1 single file works"`).

- [ ] **M1 — One file.** `app/main.f90` only. Fixed 100x100 array,
      a hot square in the middle, 1000 steps with whole-array syntax.
      Print the total heat every 100 steps. (Lessons 01–03)
- [ ] **M2 — Halo cells.** Declare the array as `u(0:nx+1, 0:ny+1)`
      so the edges need no if-statements. Add fixed (cold) boundaries.
- [ ] **M3 — Modules.** Split into `src/kinds.f90`, `src/grid.f90`
      (a `field` derived type), `src/solver.f90`. Write a Makefile that
      compiles them in the right order. (Lessons 05–06)
- [ ] **M4 — Config file.** Read nx, ny, alpha, steps, boundary from a
      namelist in `config/default.nml`; take the file name from the command
      line with `get_command_argument`. (Lesson 07)
- [ ] **M5 — Pictures.** Write a PPM image every N steps with
      `access="stream"`. Turn them into a GIF with ffmpeg.
- [ ] **M6 — Break it on purpose.** Choose a dt above the stability
      limit. Watch the checkerboard. Add a warning to your program.
- [ ] **M7 — Tests.** `test/test_heat.f90`: insulated edges must conserve
      total heat to ~1e-12; temperatures must stay within the initial range.
- [ ] **M8 — Speed.** Write a loop version, time both with
      `system_clock`, build with `-O3 -march=native`, then try
      `-fopenmp` with `!$omp parallel do`. Compare with
      `python3 ../heat2d-reference/scripts/heat.py` (pure Python and
      `--numpy`).
- [ ] **Bonus.** Port the build to fpm (`fpm.toml`). Add a heat source
      that stays hot. Try an implicit solver (needs a linear system — a
      perfect excuse to call LAPACK).
