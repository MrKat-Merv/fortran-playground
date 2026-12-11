#!/bin/sh
# Installs the Fortran toolchain on Debian or Ubuntu.
# Run once per machine:  ./setup.sh
set -e

sudo apt update
# gfortran    GNU Fortran compiler (part of GCC)
# make, git   build and version control
# gdb         debugger (works with Fortran, try: gdb ./build/heat2d)
# ffmpeg      turns simulator frames into a GIF
# liblapack-dev, libblas-dev   for calling LAPACK later
# pipx        installs Python CLI tools (fpm, fortls) without breaking apt
sudo apt install -y gfortran make git gdb ffmpeg liblapack-dev libblas-dev pipx

# fpm: the Fortran Package Manager. fortls: a language server (optional).
pipx ensurepath
pipx install fpm || echo "fpm via pipx failed - grab a binary from https://github.com/fortran-lang/fpm/releases"
pipx install fortls || true

# Vim settings for Fortran
mkdir -p "$HOME/.vim/ftplugin"
cp "$(dirname "$0")/editor/fortran.vim" "$HOME/.vim/ftplugin/fortran.vim"

echo
gfortran --version | head -1
echo "Done. Open a new terminal so pipx's PATH change takes effect."
