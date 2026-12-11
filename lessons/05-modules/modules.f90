! Lesson 05 - Modules: encapsulation, public/private, generic interfaces
!
! Build & run (from lessons/):   make run L=05
!
! A MODULE groups data, types and procedures. Compiling a module produces a
! .mod file (the compiler's interface description) plus an object file.
! Any code that "use"s the module needs the .mod to exist first, so modules
! impose a compile ORDER. The project (project/heat2d) shows this with
! separate files; here everything is in one file, module first.

module geometry
    use, intrinsic :: iso_fortran_env, only: dp => real64
    implicit none
    private                              ! everything hidden by default...
    public :: dp, pi, circle_area, swap, times_called  ! ...exported

    real(dp), parameter :: pi = acos(-1.0_dp)   ! a named constant

    integer :: call_count = 0            ! module variable: private global state

    ! A GENERIC interface: one name, several specific procedures. The compiler
    ! picks the right one from the argument types (static overloading).
    interface swap
        module procedure swap_int, swap_real
    end interface swap

contains

    function circle_area(r) result(area)
        real(dp), intent(in) :: r
        real(dp) :: area
        call_count = call_count + 1
        area = pi * r**2
        ! Don't print in here! This function is called inside a print
        ! statement, and starting I/O while I/O is in progress ("recursive
        ! I/O") is illegal in Fortran. With gfortran the program just hangs.
    end function circle_area

    integer function times_called()
        times_called = call_count          ! read-only access to private state
    end function times_called

    subroutine swap_int(a, b)
        integer, intent(inout) :: a, b
        integer :: t
        t = a; a = b; b = t
    end subroutine swap_int

    subroutine swap_real(a, b)
        real(dp), intent(inout) :: a, b
        real(dp) :: t
        t = a; a = b; b = t
    end subroutine swap_real

end module geometry


program modules
    use geometry, only: dp, pi, circle_area, swap, times_called
    implicit none

    integer :: i, j
    real(dp) :: x, y

    print *, "pi =", pi
    print *, "area r=1:", circle_area(1.0_dp)
    print *, "area r=2:", circle_area(2.0_dp)
    print *, "area r=3:", circle_area(3.0_dp)
    print *, "circle_area was called", times_called(), "times"

    i = 1; j = 2
    x = 1.5_dp; y = 2.5_dp
    call swap(i, j)        ! resolves to swap_int
    call swap(x, y)        ! resolves to swap_real
    print *, "swapped ints:", i, j, "  swapped reals:", x, y

    ! print *, call_count  ! <- would not compile: it's private
end program modules

! EXERCISES
! 1. Uncomment the call_count line and read the error.
! 2. Move the module into its own file geometry.f90 and build by hand:
!        gfortran -c geometry.f90         (creates geometry.mod + geometry.o)
!        gfortran -c modules.f90          (needs geometry.mod)
!        gfortran geometry.o modules.o -o modules
!    Now delete geometry.mod and try step 2 again.
! 3. Put a print statement inside circle_area and run again. The program
!    hangs: that's "recursive I/O" (I/O started while the outer print is
!    still running). Fortran forbids it; gfortran deadlocks. Ctrl-C out.
! 4. Add a swap for character(len=*) strings. What goes wrong if the two
!    strings have different lengths?
!
! WHY IT MATTERS
! Fortran 90 modules gave Fortran real namespaces and compile-time checked
! interfaces - fixing the biggest FORTRAN 77 weakness (COMMON blocks and
! unchecked calls, see lesson 08). But the .mod file format differs between
! compilers and even compiler versions, so you can't ship one compiled
! library to everyone - a pain C never had, since C headers are plain text.
