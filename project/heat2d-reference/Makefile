# heat2d Makefile
#   make              debug build (bounds checks, traps)   -> build/heat2d
#   make MODE=fast    optimised build (-O3 -march=native)
#   make OMP=1        enable OpenMP for the --loops solver
#   make run          build and run with config/default.nml
#   make test         build and run the tests
#   make gif          turn out/*.ppm into heat.gif (needs ffmpeg)
#   make clean
#
# ORDER MATTERS: a module must be compiled before any file that "use"s it,
# because that's when its .mod file is created. That's why SRC is listed
# by hand in dependency order instead of using a wildcard.

FC    = gfortran
MODE ?= debug
BUILD = build

ifeq ($(MODE),fast)
  FFLAGS = -O3 -march=native -std=f2018 -Wall
else
  FFLAGS = -O0 -g -std=f2018 -Wall -Wextra -Wno-compare-reals -fcheck=all \
           -fbacktrace -ffpe-trap=invalid,zero,overflow
endif
ifeq ($(OMP),1)
  FFLAGS += -fopenmp
endif

SRC  = src/kinds.f90 src/config.f90 src/grid.f90 src/solver.f90 src/output.f90
OBJ  = $(patsubst src/%.f90,$(BUILD)/%.o,$(SRC))

.PHONY: all run test gif clean
all: $(BUILD)/heat2d

$(BUILD):
	mkdir -p $(BUILD)

# Each object depends on the objects of the modules it uses.
$(BUILD)/kinds.o:
$(BUILD)/config.o: $(BUILD)/kinds.o
$(BUILD)/grid.o:   $(BUILD)/kinds.o
$(BUILD)/solver.o: $(BUILD)/kinds.o $(BUILD)/grid.o
$(BUILD)/output.o: $(BUILD)/kinds.o

$(BUILD)/%.o: src/%.f90 | $(BUILD)
	$(FC) $(FFLAGS) -J $(BUILD) -c $< -o $@

$(BUILD)/heat2d: app/main.f90 $(OBJ)
	$(FC) $(FFLAGS) -I $(BUILD) $^ -o $@

$(BUILD)/test_heat: test/test_heat.f90 $(OBJ)
	$(FC) $(FFLAGS) -I $(BUILD) $^ -o $@

run: $(BUILD)/heat2d
	./$(BUILD)/heat2d config/default.nml

test: $(BUILD)/test_heat
	./$(BUILD)/test_heat

gif:
	ffmpeg -y -loglevel error -framerate 12 -i out/frame_%04d.ppm \
	  -vf "scale=400:-1:flags=neighbor" heat.gif && echo "wrote heat.gif"

clean:
	rm -rf $(BUILD) out out-* heat.gif
