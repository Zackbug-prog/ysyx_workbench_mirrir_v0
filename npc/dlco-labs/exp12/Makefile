.DEFAULT_GOAL := all

TOPNAME = top
NXDC_FILES = top.nxdc

VERILATOR = verilator

VERILATOR_CFLAGS += -MMD --build -cc \
                    -O3 --x-assign fast --x-initial fast --noassert

BUILD_DIR = ./build
OBJ_DIR = $(BUILD_DIR)/obj_dir
BIN = $(BUILD_DIR)/$(TOPNAME)

$(shell mkdir -p $(BUILD_DIR))

# =====================================
# NVBoard
# =====================================

SRC_AUTO_BIND = $(abspath $(BUILD_DIR)/auto_bind.cpp)

$(SRC_AUTO_BIND): $(NXDC_FILES)
	python3 $(NVBOARD_HOME)/scripts/auto_pin_bind.py $^ $@

include $(NVBOARD_HOME)/scripts/nvboard.mk
LDFLAGS += -lSDL2 -lSDL2_image -lSDL2_ttf

# =====================================
# Source Files
# =====================================

VSRCS = $(shell find $(abspath ./vsrc) -name "*.v")

CSRCS = $(shell find $(abspath ./csrc) \
        -name "*.c" -or -name "*.cc" -or -name "*.cpp")

CSRCS += $(SRC_AUTO_BIND)

INCFLAGS = -I$(NVBOARD_HOME)/usr/include $(addprefix -I, $(INC_PATH))

CXXFLAGS += $(INCFLAGS) -DTOP_NAME="\"V$(TOPNAME)\""

# =====================================
# NVBoard Build
# =====================================

$(BIN): $(VSRCS) $(CSRCS) $(NVBOARD_ARCHIVE) 
	@rm -rf $(OBJ_DIR)
	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) \
		$(VSRCS) $(CSRCS) \
		$(addprefix -CFLAGS , $(CXXFLAGS)) \
		$(NVBOARD_ARCHIVE) \
		$(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) \
		--exe -o $(abspath $(BIN))

# =====================================
# Unit Tests
# =====================================

TBFLAGS = --binary --timing --assert -Wall -Wno-fatal

.PHONY: test test-regfile test-alu test-dmem test-immgen
.PHONY: test-cpu test-cpu-step build-cpu-system
.PHONY: test-cpu-system test-cpu-all

test: test-regfile test-alu test-dmem test-immgen test-cpu

test-regfile:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_regfile \
		--Mdir $(BUILD_DIR)/regfile_obj \
		vsrc/regfile.v tb/tb_regfile.sv
	./$(BUILD_DIR)/regfile_obj/Vtb_regfile

test-alu:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_alu \
		--Mdir $(BUILD_DIR)/alu_obj \
		vsrc/alu.v tb/tb_alu.sv
	./$(BUILD_DIR)/alu_obj/Vtb_alu

test-dmem:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_dmem \
		--Mdir $(BUILD_DIR)/dmem_obj \
		vsrc/dmem.v tb/tb_dmem.sv
	./$(BUILD_DIR)/dmem_obj/Vtb_dmem

test-immgen:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_immgen \
		--Mdir $(BUILD_DIR)/immgen_obj \
		vsrc/immgen.v tb/tb_immgen.sv
	./$(BUILD_DIR)/immgen_obj/Vtb_immgen

test-cpu:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_cpu \
		--Mdir $(BUILD_DIR)/cpu_obj \
		vsrc/alu.v \
		vsrc/regfile.v \
		vsrc/dmem.v \
		vsrc/immgen.v \
		vsrc/decoder.v \
		vsrc/cpu.v \
		tb/tb_cpu.sv
	./$(BUILD_DIR)/cpu_obj/Vtb_cpu

test-cpu-step:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_cpu_step \
		--Mdir $(BUILD_DIR)/cpu_step_obj \
		vsrc/alu.v \
		vsrc/regfile.v \
		vsrc/dmem.v \
		vsrc/immgen.v \
		vsrc/decoder.v \
		vsrc/cpu.v \
		tb/tb_cpu_step.sv
	./$(BUILD_DIR)/cpu_step_obj/Vtb_cpu_step

build-cpu-system:
	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_cpu_system \
		--Mdir $(BUILD_DIR)/cpu_system_obj \
		$(VSRCS) \
		tb/tb_cpu_system.sv

test-cpu-system: build-cpu-system
	./$(BUILD_DIR)/cpu_system_obj/Vtb_cpu_system

test-cpu-all: build-cpu-system
	python3 test-all.py

# =====================================
# Run
# =====================================

.PHONY: all run clean run-nvboard

all: $(BIN)

run: $(BIN)
	@$(BIN)

run-nvboard: $(BIN)
	@$(BIN)

clean:
	rm -rf $(BUILD_DIR)
