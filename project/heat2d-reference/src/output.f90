!> Writes the field as a colour PPM image (P6, binary).
!>
!> PPM is the simplest image format there is: a short text header followed
!> by raw RGB bytes. Most image viewers open it; convert with
!>   ffmpeg -i out/frame_%04d.ppm heat.gif
module output_mod
    use kinds, only: dp
    implicit none
    private
    public :: write_ppm

contains

    subroutine write_ppm(filename, u, umin, umax)
        character(len=*), intent(in) :: filename
        real(dp), intent(in) :: u(:,:)        ! interior only; bounds become 1:n
        real(dp), intent(in) :: umin, umax
        integer :: nx, ny, i, j, k, unit
        character(len=:), allocatable :: pixels
        character(len=32) :: header
        real(dp) :: t
        integer :: rgb(3)

        nx = size(u, 1)
        ny = size(u, 2)
        allocate(character(len=3*nx*ny) :: pixels)

        ! Image rows go top to bottom, so flip j to put y=0 at the bottom.
        k = 0
        do j = ny, 1, -1
            do i = 1, nx
                t = (u(i, j) - umin) / max(umax - umin, tiny(1.0_dp))
                rgb = colormap(min(max(t, 0.0_dp), 1.0_dp))
                pixels(k+1:k+1) = achar(rgb(1))
                pixels(k+2:k+2) = achar(rgb(2))
                pixels(k+3:k+3) = achar(rgb(3))
                k = k + 3
            end do
        end do

        write(header, '(a, i0, 1x, i0, a)') "P6" // new_line("a"), nx, ny, new_line("a") // "255" // new_line("a")

        ! access="stream" + form="unformatted" = raw bytes, no record markers.
        open(newunit=unit, file=filename, access="stream", form="unformatted", &
             status="replace", action="write")
        write(unit) trim(header), pixels
        close(unit)
    end subroutine write_ppm

    !> A small "heat" colour map: black -> red -> yellow -> white.
    pure function colormap(t) result(rgb)
        real(dp), intent(in) :: t
        integer :: rgb(3)
        real(dp) :: r, g, b
        r = min(1.0_dp, 3.0_dp * t)
        g = min(1.0_dp, max(0.0_dp, 3.0_dp * t - 1.0_dp))
        b = min(1.0_dp, max(0.0_dp, 3.0_dp * t - 2.0_dp))
        rgb = nint(255.0_dp * [r, g, b])
    end function colormap

end module output_mod
