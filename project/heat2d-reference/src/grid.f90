!> The temperature field: a 2D array with a one-cell "halo" of ghost cells.
!>
!> Interior cells are u(1:nx, 1:ny). The halo (index 0 and nx+1 / ny+1)
!> holds boundary values, so the stencil code never needs if-statements at
!> the edges. Custom lower bounds (0:nx+1) make this natural in Fortran.
module grid_mod
    use kinds, only: dp
    implicit none
    private
    public :: field, init_field, apply_boundary, total_heat

    type :: field
        integer  :: nx = 0, ny = 0
        real(dp) :: dx = 0.0_dp, dy = 0.0_dp
        real(dp), allocatable :: u(:,:)     !< bounds (0:nx+1, 0:ny+1)
    end type field

contains

    subroutine init_field(f, nx, ny, length)
        type(field), intent(out) :: f      ! intent(out) deallocates old data
        integer, intent(in) :: nx, ny
        real(dp), intent(in) :: length
        integer :: i, j
        real(dp) :: x, y

        f%nx = nx
        f%ny = ny
        f%dx = length / nx
        f%dy = length / ny
        allocate(f%u(0:nx+1, 0:ny+1))
        f%u = 0.0_dp

        ! Initial condition: a hot disc and a hot bar.
        ! Loop order: j outer, i inner = memory order (column-major).
        do j = 1, ny
            y = (j - 0.5_dp) * f%dy
            do i = 1, nx
                x = (i - 0.5_dp) * f%dx
                if ((x - 0.3_dp*length)**2 + (y - 0.6_dp*length)**2 < (0.12_dp*length)**2) then
                    f%u(i, j) = 1.0_dp
                end if
                if (abs(y - 0.25_dp*length) < 0.03_dp*length .and. &
                    x > 0.45_dp*length .and. x < 0.85_dp*length) then
                    f%u(i, j) = 0.8_dp
                end if
            end do
        end do
    end subroutine init_field

    !> Fill the halo according to the boundary condition.
    subroutine apply_boundary(f, kind)
        type(field), intent(inout) :: f
        character(len=*), intent(in) :: kind
        integer :: nx, ny
        nx = f%nx
        ny = f%ny
        select case (kind)
        case ("fixed")        ! Dirichlet: edges held at temperature 0
            f%u(0, :)    = 0.0_dp
            f%u(nx+1, :) = 0.0_dp
            f%u(:, 0)    = 0.0_dp
            f%u(:, ny+1) = 0.0_dp
        case ("insulated")    ! Neumann: zero heat flux, mirror the edge
            f%u(0, 1:ny)    = f%u(1, 1:ny)
            f%u(nx+1, 1:ny) = f%u(nx, 1:ny)
            f%u(1:nx, 0)    = f%u(1:nx, 1)
            f%u(1:nx, ny+1) = f%u(1:nx, ny)
        end select
    end subroutine apply_boundary

    !> Sum of temperature over interior cells, times cell area.
    pure function total_heat(f) result(q)
        type(field), intent(in) :: f
        real(dp) :: q
        q = sum(f%u(1:f%nx, 1:f%ny)) * f%dx * f%dy
    end function total_heat

end module grid_mod
