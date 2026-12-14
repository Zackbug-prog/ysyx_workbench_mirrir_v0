
# ==========================================
# Compiler configuration
# ==========================================

CC = gcc
CXX = g++

CFLAGS = -std=c11 -Wall -Wextra -O2

BUILD_DIR = build


# ==========================================
# MiniRVEMU reference model configuration
# ==========================================

EMU_DIR = csrc/emu
EMU_INC = $(EMU_DIR)/include
EMU_SRC = $(EMU_DIR)/src

EMU_OBJS = \
	$(BUILD_DIR)/emu/cpu.o \
	$(BUILD_DIR)/emu/memory.o \
	$(BUILD_DIR)/emu/exec.o


# ==========================================
# Compile MiniRVEMU reference model
# ==========================================

$(BUILD_DIR)/emu/%.o: $(EMU_SRC)/%.c $(EMU_INC)/minirv.h
	mkdir -p $(BUILD_DIR)/emu
	$(CC) $(CFLAGS) -I$(EMU_INC) -c $< -o $@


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
# Build NPC + MiniRVEMU DiffTest
# ==========================================

npc: $(EMU_OBJS) $(NPC_VSRC) $(NPC_CPP)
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

.PHONY: all npc run-npc clean

all: npc

