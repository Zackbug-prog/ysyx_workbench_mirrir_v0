#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "minirv.h"

uint8_t M[MEM_SIZE];

// ==========================================
// Address translation
// ==========================================

static uint32_t mem_offset(uint32_t addr) {

    if (addr < PMEM_BASE ||
        (uint64_t)(addr - PMEM_BASE) >= MEM_SIZE) {

        printf("[REF] Memory address out of bounds: 0x%08x\n",
               addr);

        exit(1);
    }

    return addr - PMEM_BASE;
}

// ==========================================
// Read memory
// ==========================================

uint8_t mem_read8(uint32_t addr) {
    return M[mem_offset(addr)];
}

// ==========================================
// Write memory
// ==========================================

#define UART_ADDR 0x10000000u

void mem_write8(uint32_t addr, uint8_t data) {
    
	if(addr == UART_ADDR) return;

	M[mem_offset(addr)] = data;
}

// ==========================================
// Fetch instruction
// ==========================================

uint32_t fetch_inst(void) {

    uint32_t inst =
        (uint32_t)mem_read8(cpu.pc)
        | ((uint32_t)mem_read8(cpu.pc + 1) << 8)
        | ((uint32_t)mem_read8(cpu.pc + 2) << 16)
        | ((uint32_t)mem_read8(cpu.pc + 3) << 24);

    return inst;
}

// ==========================================
// Load binary image
// ==========================================

void load_program(const char *img) {

    memset(M, 0, sizeof(M));

    FILE *fp = fopen(img, "rb");

    if (fp == NULL) {
        perror("[REF] Failed to open program image");
        exit(1);
    }

    fseek(fp, 0, SEEK_END);

    long size = ftell(fp);

    rewind(fp);

    if (size < 0 || (unsigned long)size > MEM_SIZE) {

        printf("[REF] Invalid program size: %ld\n", size);

        fclose(fp);
        exit(1);
    }

    size_t n = fread(M, 1, (size_t)size, fp);

    fclose(fp);

    if (n != (size_t)size) {
        printf("[REF] Failed to read program image\n");
        exit(1);
    }

    printf("[REF] Program loaded successfully!\n");
    printf("[REF] Base address: 0x%08x\n", PMEM_BASE);
    printf("[REF] Image size: %ld bytes\n", size);
}
