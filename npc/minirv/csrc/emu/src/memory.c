
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "minirv.h"
#include "../../../tests/difftest/test_program.h"
uint8_t M[MEM_SIZE];

// Read one byte from memory
uint8_t mem_read8(uint32_t addr) {
    if (addr >= MEM_SIZE) {
        printf("Memory read out of bounds: 0x%08x\n", addr);
        exit(1);
    }

    return M[addr];
}

// Write one byte to memory
void mem_write8(uint32_t addr, uint8_t data) {
    if (addr >= MEM_SIZE) {
        printf("Memory write out of bounds: 0x%08x\n", addr);
        exit(1);
    }

    M[addr] = data;
}

uint32_t fetch_inst(void) {
    // Check memory boundary
    if (cpu.pc > MEM_SIZE - 4) {
        printf("Instruction fetch out of memory: 0x%08x\n",
               cpu.pc);
        exit(1);
    }

    // Read 4 bytes and combine them (Little-endian)
    uint32_t inst =
        (uint32_t)mem_read8(cpu.pc) |
        ((uint32_t)mem_read8(cpu.pc + 1) << 8) |
        ((uint32_t)mem_read8(cpu.pc + 2) << 16) |
        ((uint32_t)mem_read8(cpu.pc + 3) << 24);

    return inst;
}

// Load test program and initialize data memory
void load_program(void) {
    memset(M, 0, sizeof(M));

    // Load the same program as NPC
    for (unsigned int i = 0; i < TEST_PROGRAM_SIZE; i++) {
        uint32_t inst = test_program[i];

        M[i * 4]     = inst & 0xff;
        M[i * 4 + 1] = (inst >> 8) & 0xff;
        M[i * 4 + 2] = (inst >> 16) & 0xff;
        M[i * 4 + 3] = (inst >> 24) & 0xff;
    }

    // Initialize the same data memory
    uint32_t data = TEST_DATA_WORD;

    M[TEST_DATA_ADDR]     = data & 0xff;
    M[TEST_DATA_ADDR + 1] = (data >> 8) & 0xff;
    M[TEST_DATA_ADDR + 2] = (data >> 16) & 0xff;
    M[TEST_DATA_ADDR + 3] = (data >> 24) & 0xff;
}

