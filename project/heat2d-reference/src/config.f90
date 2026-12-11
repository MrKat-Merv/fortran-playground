!> Simulation settings, read from a Fortran NAMELIST file.
module config_mod
    use kinds, only: dp
    use, intrinsic :: iso_fortran_env, only: error_unit
    implicit none
    private
    public :: sim_config, read_config, print_config

    type :: sim_config
        integer  :: nx = 200, ny = 200        !< interior grid points
        real(dp) :: length = 1.0_dp           !< domain is length x length
        real(dp) :: alpha = 1.0e-4_dp         !< thermal diffusivity
        real(dp) :: dt = 0.0_dp               !< time step; 0 = pick a stable one
        integer  :: steps = 2000
        integer  :: output_every = 200        !< write an image every N steps (0 = never)
        character(len=16)  :: boundary = "fixed"   !< "fixed" or "insulated"
        character(len=128) :: out_dir = "out"
    end type sim_config

contains

    subroutine read_config(path, cfg)
        character(len=*), intent(in) :: path
        type(sim_config), intent(out) :: cfg

        ! Namelist groups can't contain derived-type components directly in a
        ! portable way, so we read into locals and copy. Defaults come from
        ! the type's default initialisation.
        integer  :: nx, ny, steps, output_every
        real(dp) :: length, alpha, dt
        character(len=16)  :: boundary
        character(len=128) :: out_dir
        namelist /heat/ nx, ny, length, alpha, dt, steps, output_every, boundary, out_dir

        integer :: u, ios
        character(len=256) :: msg

        nx = cfg%nx; ny = cfg%ny; length = cfg%length; alpha = cfg%alpha
        dt = cfg%dt; steps = cfg%steps; output_every = cfg%output_every
        boundary = cfg%boundary; out_dir = cfg%out_dir

        open(newunit=u, file=path, status="old", action="read", iostat=ios, iomsg=msg)
        if (ios /= 0) then
            write(error_unit, '(a)') "Cannot open config: " // trim(msg)
            error stop 1
        end if
        read(u, nml=heat, iostat=ios, iomsg=msg)
        close(u)
        if (ios /= 0) then
            write(error_unit, '(a)') "Bad namelist in " // path // ": " // trim(msg)
            error stop 1
        end if

        cfg%nx = nx; cfg%ny = ny; cfg%length = length; cfg%alpha = alpha
        cfg%dt = dt; cfg%steps = steps; cfg%output_every = output_every
        cfg%boundary = boundary; cfg%out_dir = out_dir

        if (cfg%boundary /= "fixed" .and. cfg%boundary /= "insulated") then
            write(error_unit, '(a)') "boundary must be 'fixed' or 'insulated'"
            error stop 1
        end if
    end subroutine read_config

    subroutine print_config(cfg)
        type(sim_config), intent(in) :: cfg
        print '(a, i0, a, i0)',  "grid        : ", cfg%nx, " x ", cfg%ny
        print '(a, es10.3)',     "alpha       : ", cfg%alpha
        print '(a, es10.3)',     "dt          : ", cfg%dt
        print '(a, i0)',         "steps       : ", cfg%steps
        print '(a, a)',          "boundary    : ", trim(cfg%boundary)
        print '(a, a)',          "output dir  : ", trim(cfg%out_dir)
    end subroutine print_config

end module config_mod
