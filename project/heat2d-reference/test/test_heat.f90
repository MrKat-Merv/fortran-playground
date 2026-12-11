!> Tests for the solver. A failing check stops with a non-zero exit code,
!> which is what make, fpm and CI systems look for.
program test_heat
    use kinds, only: dp
    use grid_mod, only: field, init_field, apply_boundary, total_heat
    use solver_mod, only: stable_dt, step_array, step_loops
    implicit none

    type(field) :: a, b
    real(dp), allocatable :: work(:,:)
    real(dp) :: dt, q0, alpha
    integer :: n, failures

    failures = 0
    alpha = 1.0e-4_dp

    ! 1. Insulated plate: no heat may leave, so the total is conserved.
    call init_field(a, 64, 48, 1.0_dp)
    dt = stable_dt(alpha, a%dx, a%dy)
    q0 = total_heat(a)
    do n = 1, 500
        call apply_boundary(a, "insulated")
        call step_array(a, alpha, dt)
    end do
    call check("insulated plate conserves heat", &
               abs(total_heat(a) - q0) / q0 < 1.0e-12_dp)

    ! 2. Fixed cold edges: heat must leak out.
    call init_field(a, 64, 48, 1.0_dp)
    q0 = total_heat(a)
    do n = 1, 500
        call apply_boundary(a, "fixed")
        call step_array(a, alpha, dt)
    end do
    call check("fixed edges lose heat", total_heat(a) < q0)

    ! 3. Maximum principle: diffusion never creates new hot spots.
    call check("temperature stays within [0, 1]", &
               maxval(a%u) <= 1.0_dp .and. minval(a%u) >= 0.0_dp)

    ! 4. Array version and loop version agree.
    call init_field(a, 40, 40, 1.0_dp)
    call init_field(b, 40, 40, 1.0_dp)
    allocate(work, mold=b%u)
    do n = 1, 100
        call apply_boundary(a, "fixed")
        call step_array(a, alpha, dt)
        call apply_boundary(b, "fixed")
        call step_loops(b, work, alpha, dt)
    end do
    call check("array and loop solvers agree", maxval(abs(a%u - b%u)) < 1.0e-13_dp)

    if (failures > 0) then
        print '(i0, a)', failures, " test(s) FAILED"
        error stop 1
    end if
    print '(a)', "all tests passed"

contains

    subroutine check(name, ok)
        character(len=*), intent(in) :: name
        logical, intent(in) :: ok
        if (ok) then
            print '(a, a)', "  PASS  ", name
        else
            print '(a, a)', "  FAIL  ", name
            failures = failures + 1
        end if
    end subroutine check

end program test_heat
