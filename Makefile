# Check the examples.  Usage:
#
#   make check-examples                       # all examples
#   make check-examples FILES="core/flag3.md" # selected files
#   make check-examples VERBOSE=1             # also report passes

SWIPL	?= swipl
FILES	?= $(shell find core library packages usage -name '*.md' | sort)
CHECKFLAGS = $(if $(VERBOSE),--verbose)

# The checker needs xpce.  Without a display, use SDL's dummy driver.
ifeq ($(DISPLAY)$(WAYLAND_DISPLAY),)
export SDL_VIDEODRIVER ?= dummy
endif

.PHONY: check-examples
check-examples:
	$(SWIPL) tools/check_examples.pl $(CHECKFLAGS) $(FILES)
