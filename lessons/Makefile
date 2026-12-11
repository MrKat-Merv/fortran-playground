# Lessons Makefile
#   make            build every lesson into build/
#   make run L=03   build and run lesson 03 (runs inside build/, so scratch
#                   files land there and stay out of git)
#   make clean      remove build/

# (plain "=" because make predefines FC=f77; override with make FC=ifx)
FC      = gfortran
# Strict, debug-friendly flags. Learn what each one does:
#   -std=f2018        reject non-standard extensions
#   -Wall -Wextra     lots of warnings
#   -fcheck=all       runtime checks: array bounds, null pointers, ...
#   -g -fbacktrace    line numbers in crash reports
#   -ffpe-trap=...    crash on NaN-producing ops, divide by zero, overflow
FFLAGS  ?= -std=f2018 -Wall -Wextra -fcheck=all -g -fbacktrace \
           -ffpe-trap=invalid,zero,overflow -Wno-compare-reals
# Fixed-form legacy code needs the legacy standard.
LEGACY_FLAGS ?= -std=legacy -Wall -g -fcheck=all

BUILD := build
SRCS  := $(wildcard */*.f90)
LEGACY_SRCS := $(wildcard */*.f)
# 03-arrays/arrays.f90 -> build/03
BINS  := $(foreach s,$(SRCS) $(LEGACY_SRCS),$(BUILD)/$(firstword $(subst -, ,$(patsubst %/,%,$(dir $(s))))))

.PHONY: all run clean
all: $(BINS)

$(BUILD):
	mkdir -p $@

# One rule per lesson directory: build/NN from NN-*/*.f90 (or .f)
define LESSON_RULE
$(BUILD)/$(1): $(2) | $(BUILD)
	$$(FC) $(if $(filter %.f,$(2)),$$(LEGACY_FLAGS),$$(FFLAGS)) -J $(BUILD) $(2) -o $$@
endef
$(foreach s,$(SRCS) $(LEGACY_SRCS),$(eval $(call LESSON_RULE,$(firstword $(subst -, ,$(patsubst %/,%,$(dir $(s))))),$(s))))

run: $(BUILD)/$(L)
	@if [ -z "$(L)" ]; then echo "usage: make run L=03"; exit 1; fi
	cd $(BUILD) && ./$(L)

clean:
	rm -rf $(BUILD)
