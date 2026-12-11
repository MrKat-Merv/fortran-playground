! Lesson 03 - Arrays: Fortran's superpower
!
! Build & run (from lessons/):   make run L=03

program arrays
    use, intrinsic :: iso_fortran_env, only: dp => real64, int64
    implicit none

    integer :: i, j, n
    real(dp) :: v(5)                     ! fixed size, indices 1..5
    real(dp) :: offset(-2:2)             ! you choose the bounds: -2..2
    real(dp), allocatable :: a(:,:), b(:,:), c(:,:)
    integer(int64) :: t0, t1, rate
    real(dp) :: s

    ! --- 1. Array constructors and whole-array arithmetic -------------------
    v = [1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp]
    print '(a, 5f7.2)', "v         = ", v
    print '(a, 5f7.2)', "2*v + 1   = ", 2*v + 1        ! no loop needed
    print '(a, 5f7.2)', "sqrt(v)   = ", sqrt(v)        ! intrinsics are elemental
    print '(a, 5f7.2)', "v(2:4)    = ", v(2:4)         ! a slice (section)
    print '(a, 5f7.2)', "v(5:1:-1) = ", v(5:1:-1)      ! reversed with a stride
    print *, "sum =", sum(v), " max =", maxval(v), " where max:", maxloc(v)
    print *, "dot_product(v, v) =", dot_product(v, v)

    offset = [(real(i, dp), i = -2, 2)]                ! implied-do constructor
    print '(a, 5f7.2)', "offset    = ", offset
    print *, "lbound/ubound of offset:", lbound(offset), ubound(offset)

    ! --- 2. Masks: WHERE and logical arrays --------------------------------
    where (v > 2.5_dp)
        v = 0.0_dp
    elsewhere
        v = -v
    end where
    print '(a, 5f7.2)', "after where = ", v
    print *, "count(v == 0) =", count(v == 0.0_dp)
    print *, "pack (non-zero) =", pack(v, v /= 0.0_dp)

    ! --- 3. Allocatable 2D arrays and matmul --------------------------------
    n = 3
    allocate(a(n, n), b(n, n))
    a = reshape([(real(i, dp), i = 1, n*n)], [n, n])   ! fills COLUMN by column
    b = transpose(a)
    print *
    print *, "a (note: reshape fills columns first):"
    do i = 1, n
        print '(3f6.1)', a(i, :)                         ! row i
    end do
    print *, "matmul(a, b):"
    c = matmul(a, b)          ! automatic (re)allocation on assignment (F2003)
    do i = 1, n
        print '(3f8.1)', c(i, :)
    end do
    deallocate(a, b, c)       ! optional: allocatables free themselves at scope exit

    ! --- 4. Memory layout: column-major order -------------------------------
    ! a(i, j): consecutive i values are next to each other in memory.
    ! So the INNER loop should run over the FIRST index. C is the opposite.
    n = 4000
    allocate(a(n, n))
    a = 1.0_dp
    call system_clock(t0, rate)
    s = 0.0_dp
    do j = 1, n               ! good: inner loop walks memory contiguously
        do i = 1, n
            s = s + a(i, j)
        end do
    end do
    call system_clock(t1)
    print *
    print '(a, f8.4, a)', "column-order loop: ", real(t1 - t0, dp) / rate, " s"

    call system_clock(t0)
    s = 0.0_dp
    do i = 1, n               ! bad: inner loop jumps n*8 bytes every step
        do j = 1, n
            s = s + a(i, j)
        end do
    end do
    call system_clock(t1)
    print '(a, f8.4, a)', "row-order loop:    ", real(t1 - t0, dp) / rate, " s"
    print *, "(checksum", s, ")"

    ! --- 5. Bounds checking --------------------------------------------------
    ! This repo compiles lessons with -fcheck=all, so uncommenting the next
    ! line gives a clear runtime error instead of silently reading garbage.
    ! print *, a(n + 1, 1)

end program arrays

! EXERCISES
! 1. Uncomment the out-of-bounds line. Run it. Then build it by hand WITHOUT
!    -fcheck=all and see what happens instead (scary, right?).
! 2. Build a 10x10 identity matrix without any loop.
!    (Hint: a = 0; then a(i,i) needs a loop... or use reshape + a clever
!    constructor, or "do concurrent". Try more than one way.)
! 3. Compute the mean and standard deviation of 10**6 random numbers
!    (call random_number(x) fills a whole array) with whole-array syntax.
!
! WHY IT MATTERS
! Fortran 90 made arrays first-class values: slices, whole-array math, masks,
! and the compiler knows the shape. Because Fortran forbids two arguments from
! aliasing the same memory (see lesson 04), compilers can vectorise these
! operations aggressively. NumPy, MATLAB and Julia all borrowed this model -
! and NumPy even offers "Fortran order" for column-major arrays.
