
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "minirv.h"

uint8_t M[MEM_SIZE];

#define UART_STATUS_ADDR 0x10000004u
#define UART_ADDR        0x10000000u

static uint32_t uart_status = 0;

#define TIMER_LO_ADDR 0x20000000u
#define TIMER_HI_ADDR 0x20000004u

static uint32_t timer_low = 0;
static uint32_t timer_high = 0;

void difftest_set_uart_status(uint32_t status) {
    uart_status = status;
}

void difftest_set_timer_value(uint32_t addr, uint32_t value) {

    if (addr == TIMER_LO_ADDR) {
        timer_low = value;
    }
    else if (addr == TIMER_HI_ADDR) {
        timer_high = value;
    }
}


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

    // UART status register
    if (addr >= UART_STATUS_ADDR &&
        addr < UART_STATUS_ADDR + 4) {
        return (uart_status >> (8 * (addr - UART_STATUS_ADDR))) & 0xff;
    }
    
    if (addr >= TIMER_LO_ADDR && addr < TIMER_LO_ADDR + 4) {
    	return (timer_low >> (8 * (addr - TIMER_LO_ADDR))) & 0xff;
    }

    if (addr >= TIMER_HI_ADDR && addr < TIMER_HI_ADDR + 4) {
    	return (timer_high >> (8 * (addr - TIMER_HI_ADDR))) & 0xff;
    }
    return M[mem_offset(addr)];
}

// ==========================================
// Write memory
// ==========================================

void mem_write8(uint32_t addr, uint8_t data) {

    // Ignore UART output in reference model
    if (addr == UART_ADDR) {
        return;
    }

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

    // Move file pointer to end
    fseek(fp, 0, SEEK_END);

    // Get file size
    long size = ftell(fp);

    // Return to beginning
    rewind(fp);

    if (size < 0 || (unsigned long)size > MEM_SIZE) {

        printf("[REF] Invalid program size: %ld\n", size);

        fclose(fp);
        exit(1);
    }

    // Read binary image into reference memory
    size_t n = fread(M, 1, (size_t)size, fp);

    fclose(fp);

    if (n != (size_t)size) {
        printf("[REF] Failed to read program image\n");
        exit(1);
    }

    // Reset UART status
    uart_status = 0;

    printf("[REF] Program loaded successfully!\n");
    printf("[REF] Base address: 0x%08x\n", PMEM_BASE);
    printf("[REF] Image size: %ld bytes\n", size);
}

