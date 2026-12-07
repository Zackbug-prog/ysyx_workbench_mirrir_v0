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

SRC_AUTO_BIND = $(abspath $(BUILD_DIR)/auto_bind.cpp)

$(SRC_AUTO_BIND): $(NXDC_FILES)
	python3 $(NVBOARD_HOME)/scripts/auto_pin_bind.py $^ $@

VSRCS = $(shell find $(abspath ./vsrc) -name "*.v")

CSRCS = $(shell find $(abspath ./csrc) \
	-name "*.c" -or -name "*.cc" -or -name "*.cpp")

CSRCS += $(SRC_AUTO_BIND)

include $(NVBOARD_HOME)/scripts/nvboard.mk

INCFLAGS = $(addprefix -I, $(INC_PATH))
CXXFLAGS += $(INCFLAGS) -DTOP_NAME="\"V$(TOPNAME)\""
TBFLAGS = --binary --timing --assert -Wall -Wno-fatal


$(BIN): $(VSRCS) $(CSRCS) $(NVBOARD_ARCHIVE)
	@rm -rf $(OBJ_DIR)
	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) $^ \
		$(addprefix -CFLAGS , $(CXXFLAGS)) \
		$(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) --exe -o $(abspath $(BIN))


.PHONY: test test-regfile test-alu test-dmem

test: test-regfile test-alu test-dmem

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



all: $(BIN)

run: $(BIN)
	@$^

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all run clean

