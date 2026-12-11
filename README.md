# fortran-playground

Learning Fortran for fun: lessons, one real project, and notes from reading
famous Fortran code. Companion to the guide "Learning Fortran for fun".

```
fortran-playground/
├── README.md               you are here
├── setup.sh                installs the toolchain on Debian / Ubuntu
├── .gitignore              keeps build output, images, clones out of git
├── editor/
│   └── fortran.vim         vim settings for Fortran (see the guide)
├── lessons/
│   ├── Makefile            make run L=03
│   ├── 01-basics/          program structure, implicit none, loops, if
│   ├── 02-types-and-kinds/ precision, kinds, complex numbers
│   ├── 03-arrays/          slices, whole-array math, column-major order
│   ├── 04-procedures/      functions, subroutines, intent, pure, elemental
│   ├── 05-modules/         modules, private/public, generic interfaces
│   ├── 06-derived-types/   types, operators, inheritance, polymorphism
│   ├── 07-io/              formats, files, namelist, binary streams
│   └── 08-legacy/          reading FORTRAN 77: COMMON, GOTO, fixed form
├── project/
│   ├── heat2d/             YOUR simulator, built milestone by milestone
│   └── heat2d-reference/   a finished version to compare against
├── reading/
│   ├── README.md           what to clone and what to read first
│   └── src/                clones go here (ignored by git)
└── notes/
    └── journal.md          your learning log
```

## Quick start

```
./setup.sh                      # once per machine
cd lessons && make run L=01
```

Each lesson file ends with EXERCISES. Do them in place or copy the file to
`my_<name>.f90` in the same folder — the Makefile only builds the original,
so compile your copies by hand: `gfortran -Wall -fcheck=all my_x.f90 -o /tmp/x`.

## Two machines, one repo

Push to a remote (GitHub, Codeberg, or a bare repo on a USB stick), then:

```
git pull --rebase      # start of every session
git add -p && git commit
git push               # end of every session
```
