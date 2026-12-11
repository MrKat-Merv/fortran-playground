! Lesson 07 - Input/Output: formats, files, namelists, binary streams
!
! Build & run (from lessons/):   make run L=07
! The program writes its scratch files into the current directory.

program io_demo
    use, intrinsic :: iso_fortran_env, only: dp => real64, error_unit
    implicit none

    integer :: u, i, ios, n_read
    real(dp) :: data(5), back(5)
    character(len=64) :: line
    character(len=256) :: errmsg

    ! Namelist variables
    integer  :: nx = 10, steps = 100
    real(dp) :: alpha = 0.1_dp
    character(len=32) :: title = "default"
    namelist /settings/ nx, steps, alpha, title

    ! --- 1. Format descriptors ---------------------------------------------
    !   i5   integer, width 5          f10.4  fixed point, 4 decimals
    !   es12.4 scientific notation     a      character
    !   x    a space                   /      new line
    !   3(...) repeat a group
    print '(a)', "--- formats ---"
    print '(i5, 1x, f10.4, 1x, es12.4)', 42, acos(-1.0_dp), 6.02214076e23_dp
    print '(3(a, i0, :, ", "))', "a=", 1, "b=", 2, "c=", 3
    print '(a, i0.4)', "zero-padded: ", 7

    ! --- 2. Internal files: write into a string ------------------------------
    write(line, '(a, i3.3, a)') "frame_", 7, ".pgm"
    print '(a, a)', "built filename: ", trim(line)

    ! --- 3. A formatted text file --------------------------------------------
    print '(/, a)', "--- text file ---"
    data = [(real(i, dp)**2, i = 1, 5)]
    ! newunit= asks the runtime for a free unit number (F2008). Old code used
    ! hard-coded numbers like 10 and fought over them.
    open(newunit=u, file="squares.txt", status="replace", action="write")
    do i = 1, size(data)
        write(u, '(i3, f10.2)') i, data(i)
    end do
    close(u)

    open(newunit=u, file="squares.txt", status="old", action="read")
    n_read = 0
    do
        read(u, '(a)', iostat=ios) line
        if (ios /= 0) exit               ! iostat < 0 means end of file
        n_read = n_read + 1
        print '(a, a)', "read back: ", trim(line)
    end do
    close(u)
    print '(a, i0, a)', "lines read: ", n_read

    ! --- 4. Error handling instead of crashing -------------------------------
    open(newunit=u, file="does_not_exist.txt", status="old", iostat=ios, iomsg=errmsg)
    if (ios /= 0) then
        write(error_unit, '(a, a)') "expected error -> ", trim(errmsg)
    end if

    ! --- 5. NAMELIST: built-in "key = value" config files --------------------
    print '(/, a)', "--- namelist ---"
    open(newunit=u, file="settings.nml", status="replace", action="write")
    write(u, '(a)') "&settings"
    write(u, '(a)') "  nx = 64,  alpha = 0.25"
    write(u, '(a)') "  title = 'my run'"
    write(u, '(a)') "/"
    close(u)

    open(newunit=u, file="settings.nml", status="old", action="read")
    read(u, nml=settings)               ! steps is absent -> keeps its default
    close(u)
    write(*, nml=settings)              ! namelists can be printed too

    ! --- 6. Unformatted stream I/O: raw binary, like C's fwrite -------------
    print '(/, a)', "--- binary stream ---"
    open(newunit=u, file="data.bin", access="stream", form="unformatted", &
         status="replace", action="write")
    write(u) data
    close(u)
    open(newunit=u, file="data.bin", access="stream", form="unformatted", &
         status="old", action="read")
    read(u) back
    close(u)
    print *, "binary round-trip identical:", all(back == data)
    inquire(file="data.bin", size=i)
    print '(a, i0, a)', "file size: ", i, " bytes (5 x 8-byte doubles)"

end program io_demo

! EXERCISES
! 1. Write a 10x10 multiplication table to a file with one format string
!    that uses a repeat count, e.g. '(10i4)'.
! 2. Add a misspelled key (e.g. "stepz = 5") to settings.nml. What does the
!    namelist read do? Add iostat= and iomsg= to handle it gracefully.
! 3. Look at data.bin with "xxd data.bin | head". Can you spot 1.0 (in IEEE
!    754 little-endian, 1.0 is 00 00 00 00 00 00 f0 3f)?
!
! WHY IT MATTERS
! FORMAT statements date from the very first FORTRAN (1957) and were built
! for line printers and fixed-column punch cards. They are powerful but
! cryptic. NAMELIST is a hidden gem: decades before JSON or YAML, Fortran
! codes had a standard way to read config files - weather and climate models
! still configure everything with namelists today.
