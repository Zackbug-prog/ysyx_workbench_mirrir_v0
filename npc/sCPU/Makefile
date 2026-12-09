
.DEFAULT_GOAL := all

TOPNAME = top
NXDC_FILES = top.nxdc

VERILATOR = verilator

BUILD_DIR = ./build
OBJ_DIR = $(BUILD_DIR)/obj_dir
BIN = $(BUILD_DIR)/$(TOPNAME)

# =====================================
# Verilator Configuration
# =====================================

VERILATOR_CFLAGS += -MMD --build -cc \
                    -O3 \
                    --x-assign fast \
                    --x-initial fast \
                    --noassert \
                    -Wno-fatal

$(shell mkdir -p $(BUILD_DIR))

# =====================================
# NVBoard Configuration
# =====================================

SRC_AUTO_BIND = $(abspath $(BUILD_DIR)/auto_bind.cpp)

$(SRC_AUTO_BIND): $(NXDC_FILES)
	python3 $(NVBOARD_HOME)/scripts/auto_pin_bind.py $^ $@

include $(NVBOARD_HOME)/scripts/nvboard.mk

# =====================================
# Source Files
# =====================================

VSRCS = $(shell find $(abspath ./vsrc) -name "*.v")

CSRCS = $(shell find $(abspath ./csrc) \
        \( -name "*.c" -o -name "*.cc" -o -name "*.cpp" \))

CSRCS += $(SRC_AUTO_BIND)

INCFLAGS = -I$(NVBOARD_HOME)/usr/include \
           $(addprefix -I, $(INC_PATH)) \
           -Icsrc

CXXFLAGS += $(INCFLAGS) \
            -std=c++17 \
            -DTOP_NAME="\"V$(TOPNAME)\""

# =====================================
# Main NVBoard Target
# =====================================

.PHONY: all run run-nvboard clean test test-scpu

all: $(BIN)

$(BIN): $(VSRCS) $(CSRCS) $(NXDC_FILES) $(NVBOARD_ARCHIVE)
	@mkdir -p $(BUILD_DIR)
	@rm -rf $(OBJ_DIR)

	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) \
		$(VSRCS) \
		$(CSRCS) \
		$(addprefix -CFLAGS , $(CXXFLAGS)) \
		$(NVBOARD_ARCHIVE) \
		$(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) \
		--exe -o $(abspath $(BIN))

# =====================================
# Run
# =====================================

run: $(BIN)
	@$(BIN)

run-nvboard: $(BIN)
	@$(BIN)

# =====================================
# RTL Testbench
# =====================================

TBFLAGS = --binary --timing --assert -Wall -Wno-fatal

test: test-scpu

test-scpu:
	@mkdir -p $(BUILD_DIR)

	$(VERILATOR) $(TBFLAGS) \
		--top-module tb_scpu \
		--Mdir $(BUILD_DIR)/scpu_test_obj \
		vsrc/pc.v \
		vsrc/imem.v \
		vsrc/regfile.v \
		vsrc/alu.v \
		vsrc/decoder.v \
		vsrc/scpu.v \
		tb/tb_scpu.v

	./$(BUILD_DIR)/scpu_test_obj/Vtb_scpu

# =====================================
# Clean
# =====================================

clean:
	rm -rf $(BUILD_DIR)

