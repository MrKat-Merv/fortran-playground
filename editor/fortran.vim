" ~/.vim/ftplugin/fortran.vim  (setup.sh copies it there)
" Loaded automatically for *.f90, *.f, *.F90 ... when "filetype plugin on"
" is in your ~/.vimrc (it is by default in Debian's vim).

" Vim's Fortran syntax needs to know free vs fixed form. Decide by extension.
if expand('%:e') =~? '^f\(90\|95\|03\|08\)$'
  let b:fortran_free_source = 1
  let b:fortran_fixed_source = 0
else
  let b:fortran_fixed_source = 1
  let b:fortran_free_source = 0
endif
let fortran_more_precise = 1   " slower but more accurate highlighting
let fortran_do_enddo = 1       " indent DO ... END DO blocks
let fortran_indent_less = 1

setlocal expandtab shiftwidth=4 softtabstop=4
setlocal textwidth=0

" Show the 132-column limit of free form (72 for fixed form).
if get(b:, 'fortran_free_source', 0)
  setlocal colorcolumn=133
else
  setlocal colorcolumn=7,73
endif

" Fold on program units / blocks:  zc close, zo open, zR open all
setlocal foldmethod=syntax foldlevel=99

" :make runs make in the current dir; jump through errors with :cn / :cp.
" This errorformat understands gfortran's multi-line messages.
setlocal errorformat=%E%f:%l:%c:,%E%f:%l:,%C,%C%p%*[0123456789^],%C%.%#,%Z%trror:\ %m,%Z%tarning:\ %m
nnoremap <buffer> <leader>m :make<CR>:cwindow<CR>
" Compile & run just this file (handy for lessons):
nnoremap <buffer> <leader>r :!gfortran -Wall -fcheck=all -g % -o /tmp/%:t:r && /tmp/%:t:r<CR>
