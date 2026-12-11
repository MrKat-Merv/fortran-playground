! Lesson 01 - Basics: program structure, variables, control flow
!
! Build & run (from lessons/):   make run L=01
!
! Read this file top to bottom. Every comment is part of the lesson.

program basics
    ! "implicit none" switches OFF implicit typing. Without it, any undeclared
    ! name starting with I..N is silently an INTEGER and anything else a REAL.
    ! A typo like "totl = totl + x" would create a brand-new variable instead
    ! of being an error. Put this line in EVERY program, module and procedure.
    implicit none

    ! Declarations must all come before the first executable statement.
    integer :: i, n
    real    :: x, total
    logical :: is_big
    character(len=20) :: name

    name = "Fortran"            ! strings are fixed length, padded with blanks
    n = 10
    total = 0.0

    ! "print *" uses list-directed (automatic) formatting.
    print *, "Hello from ", trim(name), "!"   ! trim() removes trailing blanks

    ! The DO loop. Bounds are inclusive: this runs i = 1, 2, ..., n.
    do i = 1, n
        x = real(i)             ! explicit conversion integer -> real
        total = total + x**2    ! ** is exponentiation, built into the language
    end do
    print *, "Sum of squares 1..10 =", total

    ! A loop with a step, counting down.
    do i = 10, 1, -3
        write(*, '(a, i0)') "countdown: ", i   ! i0 = "integer, minimal width"
    end do

    ! IF / ELSE IF / ELSE. Comparison operators: ==  /=  <  <=  >  >=
    ! (old spellings .eq. .ne. .lt. .le. .gt. .ge. still work - you'll see them
    ! in legacy code). Logical operators: .and. .or. .not. .eqv. .neqv.
    is_big = total > 300.0
    if (is_big .and. n == 10) then
        print *, "That is a big total."
    else if (total > 100.0) then
        print *, "Medium."
    else
        print *, "Small."
    end if

    ! SELECT CASE works on integers, characters and logicals - including ranges.
    select case (n)
    case (:0)
        print *, "n is not positive"
    case (1:9)
        print *, "n is a single digit"
    case default
        print *, "n has two or more digits"
    end select

    ! Loop control: EXIT leaves a loop, CYCLE skips to the next iteration.
    ! A DO with no bounds loops forever until EXIT. Named loops help in nests.
    i = 0
    outer: do
        i = i + 1
        if (mod(i, 2) == 0) cycle outer   ! skip even numbers
        if (i > 7) exit outer
        write(*, '(a, i0)') "odd: ", i
    end do outer

    ! GOTCHA: integer division truncates toward zero.
    print *, "7/2 =", 7/2, "   7.0/2 =", 7.0/2, "   -7/2 =", -7/2

end program basics

! EXERCISES
! 1. Remove "implicit none", misspell "total" as "totl" in the loop, and see
!    that it still compiles. Then put "implicit none" back and read the error.
! 2. Print the first 20 Fibonacci numbers. Which iteration overflows if you use
!    a default integer and go to 50? (Lesson 02 explains why.)
! 3. Write FizzBuzz using select case on mod(i, 15).
!
! WHY IT MATTERS
! Implicit typing came from 1957: saving keystrokes on punch cards was worth
! the risk. It is the classic example of a convenience that turned into a
! decades-long source of silent bugs. Modern languages require declarations
! (or infer types safely) precisely because of lessons like this.
