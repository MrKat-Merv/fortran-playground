# Reading real Fortran

Clone into `reading/src/` (git ignores it), read, and keep notes in this
folder — one file per project, e.g. `minpack.md`.

```
cd reading && mkdir -p src && cd src
git clone --depth 1 https://github.com/fortran-lang/minpack
git clone --depth 1 https://github.com/Reference-LAPACK/lapack
git clone --depth 1 https://github.com/fortran-lang/fpm
git clone --depth 1 https://github.com/fortran-lang/stdlib
```

## Suggested order

1. **MINPACK** (1980, modernised 2021+) — read the same algorithm twice:
   find the original FORTRAN 77 in the git history, then the modern
   `src/minpack.f90`. Start with `enorm` (a careful vector norm that avoids
   overflow), then `hybrd` (nonlinear equations solver).
2. **Reference LAPACK** — `BLAS/SRC/daxpy.f` (y = a*x + y, ~60 lines,
   with loop unrolling), then `SRC/dgesv.f` (solve Ax = b) and follow the
   calls it makes: `dgetrf` -> `dgetrf2` -> `dlaswp` / `dtrsm`. Learn the
   naming code: D=double, GE=general matrix, SV=solve, TRF=triangular
   factorisation.
3. **fpm** — a modern application, not numerics: command-line parsing,
   TOML, dependency graphs, all in Fortran 2008. Shows what the language
   feels like for "ordinary" software.
4. **stdlib** — community standard library. Look at how they fake generics
   with the `fypp` preprocessor (files ending `.fypp`): a direct view of a
   language limitation and its workaround.

## Note template

```
# <project> — <file>

What it does:
Fortran version / style (fixed form? modules? COMMON?):
Things I didn't understand:
Clever tricks:
Things I'd do differently today:
```
