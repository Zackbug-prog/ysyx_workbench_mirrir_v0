#include "memory.h"
#include "../../tests/difftest/test_program.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>

static uint8_t M[MEM_SIZE];

// Write a 32-bit instruction/data into memory
static void write_init_word(uint32_t addr, uint32_t data) {
    M[addr]     = data & 0xff;
    M[addr + 1] = (data >> 8) & 0xff;
    M[addr + 2] = (data >> 16) & 0xff;
    M[addr + 3] = (data >> 24) & 0xff;
}

void pmem_init(void) {
    memset(M, 0, sizeof(M));

    // =================================
    // Test program
    // =================================

    for (unsigned int i = 0; i < TEST_PROGRAM_SIZE; i++) {
    	write_init_word(i * 4, test_program[i]);
    }

    write_init_word(0x100, 0x12345678);
}

// Read an aligned 32-bit word
uint32_t pmem_read(uint32_t addr) {

    addr &= ~0x3u;

    if (addr > MEM_SIZE - 4) {
        printf("Memory read out of bounds: 0x%08x\n", addr);
        exit(1);
    }

    return (uint32_t)M[addr]
         | ((uint32_t)M[addr + 1] << 8)
         | ((uint32_t)M[addr + 2] << 16)
         | ((uint32_t)M[addr + 3] << 24);
}

// Write selected byte lanes
void pmem_write(
    uint32_t addr,
    uint32_t data,
    uint8_t wmask
) {

    addr &= ~0x3u;

    if (addr > MEM_SIZE - 4) {
        printf("Memory write out of bounds: 0x%08x\n", addr);
        exit(1);
    }

    for (int i = 0; i < 4; i++) {

        if (wmask & (1u << i)) {
            M[addr + i] = (data >> (8 * i)) & 0xff;
        }

    }
}

