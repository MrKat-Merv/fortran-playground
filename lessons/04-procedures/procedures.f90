! Lesson 04 - Procedures: functions, subroutines, intent, pure, elemental
!
! Build & run (from lessons/):   make run L=04

program procedures
    use, intrinsic :: iso_fortran_env, only: dp => real64
    implicit none

    real(dp) :: x, y, arr(4)
    integer :: k

    ! A FUNCTION returns a value; a SUBROUTINE is invoked with CALL.
    print *, "hypotenuse(3,4) =", hypotenuse(3.0_dp, 4.0_dp)

    x = 1.0_dp
    y = 2.0_dp
    call swap(x, y)                  ! arguments are passed by REFERENCE
    print *, "after swap: x =", x, " y =", y

    ! ELEMENTAL procedures are written for scalars but work on whole arrays.
    arr = [0.0_dp, 1.0_dp, 2.0_dp, 3.0_dp]
    print '(a, 4f8.3)', "sigmoid(arr) = ", sigmoid(arr)

    ! Optional and keyword arguments.
    call greet("Ada")
    call greet("Grace", times=2)
    call greet(times=1, who="John")

    ! Recursion must be declared (before F2018 it was off by default).
    do k = 0, 10, 5
        print *, "factorial(", k, ") =", factorial(k)
    end do

contains
    ! Procedures after CONTAINS are "internal": they see the host's variables
    ! and the compiler knows their interfaces, so argument mistakes are caught
    ! at compile time. (Old external procedures had NO such checks.)

    ! PURE = no side effects (no I/O, no changing global state).
    ! INTENT(IN) = the procedure promises not to modify the argument.
    pure function hypotenuse(a, b) result(h)
        real(dp), intent(in) :: a, b
        real(dp) :: h
        h = sqrt(a**2 + b**2)
    end function hypotenuse

    subroutine swap(a, b)
        real(dp), intent(inout) :: a, b      ! read AND modified
        real(dp) :: tmp
        tmp = a
        a = b
        b = tmp
    end subroutine swap

    elemental function sigmoid(z) result(s)
        real(dp), intent(in) :: z
        real(dp) :: s
        s = 1.0_dp / (1.0_dp + exp(-z))
    end function sigmoid

    subroutine greet(who, times)
        character(len=*), intent(in) :: who  ! len=* : takes the caller's length
        integer, intent(in), optional :: times
        integer :: n, i
        n = 1
        if (present(times)) n = times
        do i = 1, n
            print *, "Hello, ", who
        end do
    end subroutine greet

    recursive function factorial(n) result(f)
        integer, intent(in) :: n
        integer :: f
        if (n <= 1) then
            f = 1
        else
            f = n * factorial(n - 1)
        end if
    end function factorial

end program procedures

! EXERCISES
! 1. In swap, change intent(inout) to intent(in) and read the compiler error.
! 2. factorial(13) overflows a default integer. Make it return integer(int64).
!    What is the largest n that fits now?
! 3. Write an elemental function clamp(x, lo, hi) and call it on an array
!    with scalar lo and hi.
! 4. Write a function that takes an assumed-shape array "real(dp), intent(in)
!    :: x(:)" and returns its mean. Notice you never pass the length.
!
! WHY IT MATTERS
! INTENT and PURE give the compiler (and the reader) guarantees that C
! pointers can't. Fortran also assumes arguments don't alias each other,
! so the optimiser can keep values in registers and vectorise. C needed the
! "restrict" keyword (C99) to even approach this. The flip side: if you DO
! pass the same variable twice, e.g. call swap(x, x), the behaviour is your
! problem, not the compiler's.
