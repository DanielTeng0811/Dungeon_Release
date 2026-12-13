CC      ?= gcc
CFLAGS  ?= -std=c11 -Wall -Wextra -g

SRC_DIRS := src src/core src/entities src/world
CPPFLAGS += $(addprefix -I,$(SRC_DIRS))
SRCS     := $(foreach d,$(SRC_DIRS),$(wildcard $(d)/*.c))
HDRS     := $(foreach d,$(SRC_DIRS),$(wildcard $(d)/*.h))

# Windows (MinGW / mingw32-make) builds dungeon.exe and cleans with del.
ifeq ($(OS),Windows_NT)
  TARGET := dungeon.exe
  CLEAN  := del /Q /F dungeon.exe 2>nul
else
  TARGET := dungeon
  CLEAN  := rm -rf dungeon dungeon.exe dungeon.dSYM
endif

# One compiler call, no object files: no mkdir needed, so it works in cmd, PowerShell and sh.
$(TARGET): $(SRCS) $(HDRS)
	$(CC) $(CPPFLAGS) $(CFLAGS) -o $@ $(SRCS)

clean:
	-$(CLEAN)

.PHONY: clean
