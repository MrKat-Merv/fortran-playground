! Lesson 06 - Derived types and object-oriented Fortran (2003+)
!
! Build & run (from lessons/):   make run L=06

module vectors
    use, intrinsic :: iso_fortran_env, only: dp => real64
    implicit none
    private
    public :: dp, vec2, operator(+), operator(*)

    ! A derived type is like a C struct.
    type :: vec2
        real(dp) :: x = 0.0_dp, y = 0.0_dp   ! default initialisation
    contains
        procedure :: norm => vec2_norm         ! a type-bound procedure (method)
    end type vec2

    ! Operator overloading.
    interface operator(+)
        module procedure vec2_add
    end interface
    interface operator(*)
        module procedure scalar_times_vec2
    end interface

contains

    pure function vec2_norm(self) result(n)
        class(vec2), intent(in) :: self       ! "class" = this type or a child
        real(dp) :: n
        n = sqrt(self%x**2 + self%y**2)       ! % accesses a component
    end function vec2_norm

    pure function vec2_add(a, b) result(c)
        type(vec2), intent(in) :: a, b
        type(vec2) :: c
        c = vec2(a%x + b%x, a%y + b%y)        ! default structure constructor
    end function vec2_add

    pure function scalar_times_vec2(s, v) result(c)
        real(dp), intent(in) :: s
        type(vec2), intent(in) :: v
        type(vec2) :: c
        c = vec2(s * v%x, s * v%y)
    end function scalar_times_vec2

end module vectors


module shapes
    use vectors, only: dp
    implicit none
    private
    public :: shape, circle, rectangle, shape_box

    ! An ABSTRACT type cannot be instantiated; it defines an interface.
    type, abstract :: shape
        character(len=:), allocatable :: label   ! deferred-length string
    contains
        procedure(area_iface), deferred :: area  ! children MUST implement it
        procedure :: describe
    end type shape

    abstract interface
        pure function area_iface(self) result(a)
            import :: shape, dp
            class(shape), intent(in) :: self
            real(dp) :: a
        end function area_iface
    end interface

    ! Inheritance with EXTENDS.
    type, extends(shape) :: circle
        real(dp) :: r = 1.0_dp
    contains
        procedure :: area => circle_area
    end type circle

    type, extends(shape) :: rectangle
        real(dp) :: w = 1.0_dp, h = 1.0_dp
    contains
        procedure :: area => rectangle_area
    end type rectangle

    ! Fortran has no array of polymorphic pointers like C++'s vector<Shape*>.
    ! The idiom is a wrapper type holding a polymorphic allocatable.
    type :: shape_box
        class(shape), allocatable :: item
    end type shape_box

contains

    pure function circle_area(self) result(a)
        class(circle), intent(in) :: self
        real(dp) :: a
        a = acos(-1.0_dp) * self%r**2
    end function circle_area

    pure function rectangle_area(self) result(a)
        class(rectangle), intent(in) :: self
        real(dp) :: a
        a = self%w * self%h
    end function rectangle_area

    subroutine describe(self)
        class(shape), intent(in) :: self
        ! SELECT TYPE does a runtime type check (like a safe downcast).
        select type (self)
        type is (circle)
            print '(a, a, f6.2, a, f8.3)', self%label, ": circle r=", self%r, &
                  "  area=", self%area()       ! & continues a line
        type is (rectangle)
            print '(a, a, 2f6.2, a, f8.3)', self%label, ": rect w,h=", self%w, &
                  self%h, "  area=", self%area()
        class default
            print *, "unknown shape"
        end select
    end subroutine describe

end module shapes


program oop_demo
    use vectors
    use shapes
    implicit none

    type(vec2) :: a, b
    type(shape_box) :: things(3)
    integer :: i
    real(dp) :: total

    a = vec2(3.0_dp, 4.0_dp)
    b = vec2(y=1.0_dp)                    ! keyword constructor, x uses default
    print *, "|a| =", a%norm()
    print *, "a + 2*b =", a + 2.0_dp * b

    ! allocate(..., source=...) creates the polymorphic object. (F2008 also
    ! allows plain "things(1)%item = circle(...)", but some gfortran
    ! versions crash on it - compiler maturity is a real Fortran issue.)
    allocate(things(1)%item, source=circle(label="sun", r=2.0_dp))
    allocate(things(2)%item, source=rectangle(label="door", w=1.0_dp, h=2.0_dp))
    allocate(things(3)%item, source=circle(label="coin", r=0.5_dp))

    total = 0.0_dp
    do i = 1, size(things)
        call things(i)%item%describe()     ! dynamic dispatch
        total = total + things(i)%item%area()
    end do
    print *, "total area =", total
end program oop_demo

! EXERCISES
! 1. Add a "triangle" type (base, height). The compiler forces you to
!    implement area - try leaving it out first.
! 2. Add a vec2 dot product as operator(.dot.) - Fortran lets you define
!    your own named operators.
! 3. Sort "things" by area (write a simple insertion sort that swaps the
!    shape_box elements; move_alloc() is useful here).
!
! WHY IT MATTERS
! Object orientation arrived in Fortran 2003, about 20 years after C++.
! It works, but notice the friction: the wrapper type for polymorphic
! arrays, the verbose abstract interface, select type. Compiler support for
! these features took most of the 2010s to become reliable. By then, most
! new non-numerical software had long since moved to C++, Java and Python.
