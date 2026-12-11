! Lesson 02 - Types and KINDs: numbers the way scientists need them
!
! Build & run (from lessons/):   make run L=02

program kinds
    ! iso_fortran_env is a standard module (Fortran 2008) that gives portable
    ! names for sizes. Old code used "real*8" or "double precision" instead.
    use, intrinsic :: iso_fortran_env, only: int32, int64, real32, real64
    implicit none

    ! A "kind" parameter selects the precision of a numeric type.
    ! Convention: define dp once and use it everywhere.
    integer, parameter :: sp = real32, dp = real64

    real(sp) :: a_single
    real(dp) :: a_double, sum_dp
    integer(int32) :: small_int
    integer(int64) :: big_int
    complex(dp) :: z
    integer :: i

    ! --- 1. Literal constants have kinds too -------------------------------
    ! 0.1 is a DEFAULT (single precision) literal. Assigning it to a double
    ! does NOT recover the lost digits. This is the #1 beginner precision bug.
    a_double = 0.1
    print '(a, f22.18)', "0.1     stored in dp: ", a_double
    a_double = 0.1_dp
    print '(a, f22.18)', "0.1_dp  stored in dp: ", a_double

    ! --- 2. Precision limits, queried from the language itself --------------
    print *
    print *, "single: digits =", precision(a_single), " epsilon =", epsilon(a_single)
    print *, "double: digits =", precision(a_double), " epsilon =", epsilon(a_double)
    print *, "largest int32 =", huge(small_int)
    print *, "largest int64 =", huge(big_int)
    print *, "largest real64 =", huge(a_double)

    ! --- 3. Rounding error accumulates -------------------------------------
    a_single = 0.0_sp
    sum_dp = 0.0_dp
    do i = 1, 10000000
        a_single = a_single + 0.1_sp
        sum_dp = sum_dp + 0.1_dp
    end do
    print *
    print *, "Adding 0.1 ten million times (exact answer 1000000):"
    print *, "  single:", a_single
    print *, "  double:", sum_dp

    ! --- 4. Complex numbers are a built-in type since FORTRAN IV (1962) -----
    z = cmplx(0.0_dp, 1.0_dp, kind=dp)        ! the imaginary unit i
    print *
    print *, "i**2         =", z**2
    print *, "exp(i*pi)    =", exp(z * acos(-1.0_dp))
    print *, "abs(3+4i)    =", abs(cmplx(3.0_dp, 4.0_dp, kind=dp))

    ! --- 5. Mixed-kind arithmetic promotes to the wider kind ----------------
    small_int = 7
    print *
    print *, "int32 * dp  ->", small_int * 1.5_dp

end program kinds

! EXERCISES
! 1. Compute the harmonic series sum(1/k) for k=1..10**8 forwards and then
!    backwards (k from 10**8 down to 1) in single precision. Which is more
!    accurate, and why? (Hint: adding small numbers to a big one loses them.)
! 2. Use selected_real_kind(p=30) to ask for 30 decimal digits. Does gfortran
!    give you quad precision? Print precision() of a variable of that kind.
! 3. Set an int32 to huge(0_int32) and add 1. Compile with -ftrapv and without.
!
! WHY IT MATTERS
! Fortran made numerical precision a first-class, portable language concept.
! In 1960s C-less computing, every machine had different word sizes; Fortran's
! later KIND system lets you say "I need 15 digits" and let the compiler pick
! the hardware type. Built-in complex numbers are why physics and electrical
! engineering codes stayed in Fortran for so long (C only got them in 1999).
