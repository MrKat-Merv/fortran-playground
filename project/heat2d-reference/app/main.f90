!> heat2d: simulate heat spreading across a metal plate.
!>
!> Usage:  ./build/heat2d [config.nml] [--loops]
program heat2d
    use kinds, only: dp, i8
    use config_mod, only: sim_config, read_config, print_config
    use grid_mod, only: field, init_field, apply_boundary, total_heat
    use solver_mod, only: stable_dt, step_array, step_loops
    use output_mod, only: write_ppm
    implicit none

    type(sim_config) :: cfg
    type(field) :: f
    real(dp), allocatable :: work(:,:)
    character(len=256) :: arg, cfg_path, fname
    logical :: use_loops
    integer :: n, frame, csv
    integer(i8) :: t0, t1, rate
    real(dp) :: q0, umax0, dt_limit

    ! --- command line ---------------------------------------------------------
    cfg_path = "config/default.nml"
    use_loops = .false.
    do n = 1, command_argument_count()
        call get_command_argument(n, arg)
        if (arg == "--loops") then
            use_loops = .true.
        else
            cfg_path = arg
        end if
    end do

    ! --- setup ------------------------------------------------------------------
    call read_config(trim(cfg_path), cfg)
    call init_field(f, cfg%nx, cfg%ny, cfg%length)
    dt_limit = stable_dt(cfg%alpha, f%dx, f%dy) / 0.9_dp
    if (cfg%dt <= 0.0_dp) cfg%dt = stable_dt(cfg%alpha, f%dx, f%dy)
    if (cfg%dt > dt_limit) then
        print '(a, es10.3, a)', "WARNING: dt exceeds stability limit ", dt_limit, &
              " - expect the solution to blow up (try it!)"
    end if
    call print_config(cfg)
    print '(a, a)', "method      : ", merge("loops ", "arrays", use_loops)

    if (use_loops) allocate(work, mold=f%u)   ! same shape and bounds as f%u

    call execute_command_line("mkdir -p " // trim(cfg%out_dir))
    open(newunit=csv, file=trim(cfg%out_dir) // "/heat.csv", status="replace", action="write")
    write(csv, '(a)') "step,time,total_heat,max_temp"

    q0 = total_heat(f)
    umax0 = maxval(f%u)
    frame = 0

    ! --- time loop ------------------------------------------------------------
    call system_clock(t0, rate)
    do n = 0, cfg%steps
        if (n > 0) then
            call apply_boundary(f, trim(cfg%boundary))
            if (use_loops) then
                call step_loops(f, work, cfg%alpha, cfg%dt)
            else
                call step_array(f, cfg%alpha, cfg%dt)
            end if
        end if

        if (mod(n, 50) == 0) then
            write(csv, '(i0, 3(",", es16.8))') n, n*cfg%dt, total_heat(f), maxval(f%u(1:f%nx, 1:f%ny))
        end if

        if (cfg%output_every > 0) then
            if (mod(n, cfg%output_every) == 0) then
                write(fname, '(a, "/frame_", i4.4, ".ppm")') trim(cfg%out_dir), frame
                call write_ppm(trim(fname), f%u(1:f%nx, 1:f%ny), 0.0_dp, umax0)
                frame = frame + 1
            end if
        end if
    end do
    call system_clock(t1)
    close(csv)

    ! --- summary ----------------------------------------------------------------
    print *
    print '(a, f9.3, a)',  "wall time   : ", real(t1 - t0, dp) / rate, " s"
    print '(a, f9.2)',     "Mcell-updates/s:", &
          real(cfg%nx, dp) * cfg%ny * cfg%steps / (real(t1 - t0, dp) / rate) / 1.0e6_dp
    print '(a, es12.5)',   "heat start  : ", q0
    print '(a, es12.5)',   "heat end    : ", total_heat(f)
    print '(a, i0, a, a)', "wrote ", frame, " frames to ", trim(cfg%out_dir)
end program heat2d
