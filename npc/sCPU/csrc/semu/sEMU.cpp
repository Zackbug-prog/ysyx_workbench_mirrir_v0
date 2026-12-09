#include "semu.h"

static CPUState cpu;

// Program ROM
static const uint8_t rom[] = {
    0x81, // LI R0, 1
    0x90, // LI R1, 0
    0xA1, // LI R2, 1
    0xBB, // LI R3, 11

    0x14, // ADD R1, R1, R0
    0x02, // ADD R0, R0, R2
    0xD3, // BNE 4, R3

    0x40  // Invalid instruction: stop
};

#define ROM_SIZE (sizeof(rom) / sizeof(rom[0]))

void semu_init(void) {
    semu_reset();
}

void semu_reset(void) {
    cpu.pc = 0;

    for (int i = 0; i < GPR_NUM; i++) {
        cpu.gpr[i] = 0;
    }

    cpu.halted = false;
}


uint8_t *ref_get_regs(void) {
    return cpu.gpr;
}

uint8_t ref_get_pc(void) {
    return cpu.pc;
}

const CPUState *semu_get_state(void) {
    return &cpu;
}

bool semu_step(void) {

    if (cpu.halted) {
        return false;
    }

    // Fetch
    if (cpu.pc >= ROM_SIZE) {
        cpu.halted = true;
        return false;
    }

    uint8_t inst = rom[cpu.pc];

    uint8_t opcode = (inst >> 6) & 0x03;

    // Decode and Execute
    switch (opcode) {

        // ADD: 00 rd rs1 rs2
        case 0b00: {
            uint8_t rd  = (inst >> 4) & 0x03;
            uint8_t rs1 = (inst >> 2) & 0x03;
            uint8_t rs2 = inst & 0x03;

            uint8_t result =
                (uint8_t)(cpu.gpr[rs1] + cpu.gpr[rs2]);

            cpu.gpr[rd] = result;
            cpu.pc++;
            break;
        }

        // LI: 10 rd imm
        case 0b10: {
            uint8_t rd  = (inst >> 4) & 0x03;
            uint8_t imm = inst & 0x0F;

            cpu.gpr[rd] = imm;
            cpu.pc++;
            break;
        }

        // BNE: 11 addr rs2
        case 0b11: {
            uint8_t addr = (inst >> 2) & 0x0F;
            uint8_t rs2  = inst & 0x03;

            if (cpu.gpr[0] != cpu.gpr[rs2]) {
                cpu.pc = addr;
            } else {
                cpu.pc++;
            }
            break;
        }

        // Invalid opcode
        default: {
            cpu.halted = true;
            return false;
        }
    }

    return true;
}

