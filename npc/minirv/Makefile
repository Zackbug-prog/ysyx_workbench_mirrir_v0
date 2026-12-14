
# ==========================================
# Compiler configuration
# ==========================================

CC = gcc
CXX = g++

CFLAGS = -std=c11 -Wall -Wextra -O2
BUILD_DIR = build


# ==========================================
# MiniRVEMU standalone configuration
# ==========================================

EMU_DIR = csrc/emu
EMU_INC = $(EMU_DIR)/include
EMU_SRC = $(EMU_DIR)/src

EMU_SRCS = \
	$(EMU_SRC)/cpu.c \
	$(EMU_SRC)/memory.c \
	$(EMU_SRC)/exec.c \
	$(EMU_SRC)/main.c

EMU_TARGET = $(BUILD_DIR)/minirv-emu


# ==========================================
# Build standalone MiniRVEMU
# ==========================================

all: emu

emu: $(EMU_TARGET)

$(EMU_TARGET): $(EMU_SRCS) $(EMU_INC)/minirv.h tests/difftest/test_program.h
	mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -I$(EMU_INC) $(EMU_SRCS) -o $@


# ==========================================
# Run standalone MiniRVEMU
# ==========================================

run: emu
	./$(EMU_TARGET)


# ==========================================
# Verilator configuration
# ==========================================

VERILATOR = verilator

NPC_VSRC = \
	vsrc/top.v \
	vsrc/fetch.v \
	vsrc/decode.v \
	vsrc/execution.v \
	vsrc/write_back.v \
	vsrc/registerFile.v \
	vsrc/load_store.v

NPC_CPP = \
	csrc/npc/main.cpp \
	csrc/npc/memory.cpp

NPC_TARGET = $(abspath $(BUILD_DIR)/minirv-npc)
NPC_MDIR = $(BUILD_DIR)/obj_dir


# ==========================================
# MiniRVEMU reference model objects
# ==========================================

EMU_OBJS = \
	$(BUILD_DIR)/emu/cpu.o \
	$(BUILD_DIR)/emu/memory.o \
	$(BUILD_DIR)/emu/exec.o

EMU_TEST_HEADER = tests/difftest/test_program.h

# Compile MiniRVEMU C files using GCC
$(BUILD_DIR)/emu/%.o: $(EMU_SRC)/%.c $(EMU_INC)/minirv.h $(EMU_TEST_HEADER)
	mkdir -p $(BUILD_DIR)/emu
	$(CC) $(CFLAGS) -I$(EMU_INC) -c $< -o $@


# ==========================================
# Build NPC + MiniRVEMU reference model
# ==========================================

npc: $(EMU_OBJS)
	mkdir -p $(BUILD_DIR)

	$(VERILATOR) --cc --exe --build \
		--top-module top \
		--Mdir $(NPC_MDIR) \
		-Wall -Wno-fatal \
		-CFLAGS "-std=c++17 -I$(abspath csrc/npc) -I$(abspath $(EMU_INC))" \
		-LDFLAGS "$(abspath $(EMU_OBJS))" \
		$(NPC_VSRC) $(NPC_CPP) \
		-o $(NPC_TARGET)


# ==========================================
# Run NPC
# ==========================================

IMG ?= ../../am-kernels/tests/cpu-tests/build/dummy-minirv-npc.bin

run-npc: npc
	./$(BUILD_DIR)/minirv-npc $(IMG)

# ==========================================
# Clean
# ==========================================

clean:
	rm -rf $(BUILD_DIR)


# ==========================================
# Phony targets
# ==========================================

.PHONY: all emu run npc run-npc clean

