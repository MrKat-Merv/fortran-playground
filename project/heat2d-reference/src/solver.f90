!> Explicit finite-difference solver for the 2D heat equation
!>
!>     du/dt = alpha * (d2u/dx2 + d2u/dy2)
!>
!> Forward Euler in time, 5-point stencil in space ("FTCS" scheme).
!> Two implementations of one step are provided so you can compare styles
!> and speed: whole-array syntax, and explicit loops (OpenMP-ready).
module solver_mod
    use kinds, only: dp
    use grid_mod, only: field
    implicit none
    private
    public :: stable_dt, step_array, step_loops

contains

    !> Largest stable time step for FTCS, times a safety factor.
    !> Stability needs alpha*dt*(1/dx^2 + 1/dy^2) <= 1/2.
    pure function stable_dt(alpha, dx, dy) result(dt)
        real(dp), intent(in) :: alpha, dx, dy
        real(dp) :: dt
        dt = 0.9_dp * 0.5_dp / (alpha * (1.0_dp/dx**2 + 1.0_dp/dy**2))
    end function stable_dt

    !> One step using whole-array expressions. Reads like the maths.
    !> The right-hand side is fully evaluated before assignment, so a
    !> temporary is created behind the scenes - correct, but costs memory.
    subroutine step_array(f, alpha, dt)
        type(field), intent(inout) :: f
        real(dp), intent(in) :: alpha, dt
        integer :: nx, ny
        real(dp) :: cx, cy
        nx = f%nx
        ny = f%ny
        cx = alpha * dt / f%dx**2
        cy = alpha * dt / f%dy**2

        f%u(1:nx, 1:ny) = f%u(1:nx, 1:ny)                                    &
            + cx * (f%u(2:nx+1, 1:ny) - 2.0_dp*f%u(1:nx, 1:ny) + f%u(0:nx-1, 1:ny)) &
            + cy * (f%u(1:nx, 2:ny+1) - 2.0_dp*f%u(1:nx, 1:ny) + f%u(1:nx, 0:ny-1))
    end subroutine step_array

    !> Same step with explicit loops into a work array. "unew" must have the
    !> same bounds as f%u. Build with "make OMP=1" to run it on all cores.
    subroutine step_loops(f, unew, alpha, dt)
        type(field), intent(inout) :: f
        real(dp), intent(inout) :: unew(0:, 0:)   ! assumed shape, lower bound 0
        real(dp), intent(in) :: alpha, dt
        integer :: i, j, nx, ny
        real(dp) :: cx, cy
        nx = f%nx
        ny = f%ny
        cx = alpha * dt / f%dx**2
        cy = alpha * dt / f%dy**2

        !$omp parallel do private(i)
        do j = 1, ny
            do i = 1, nx           ! inner loop over the first index
                unew(i, j) = f%u(i, j) &
                    + cx * (f%u(i+1, j) - 2.0_dp*f%u(i, j) + f%u(i-1, j)) &
                    + cy * (f%u(i, j+1) - 2.0_dp*f%u(i, j) + f%u(i, j-1))
            end do
        end do
        !$omp end parallel do

        f%u(1:nx, 1:ny) = unew(1:nx, 1:ny)
    end subroutine step_loops

end module solver_mod
