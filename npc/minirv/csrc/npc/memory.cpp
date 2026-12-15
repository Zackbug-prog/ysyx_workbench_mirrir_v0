#include "memory.h"

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

static uint8_t M[NPC_MEM_SIZE];
static uint32_t uart_status = 0;

#define TIMER_LO_ADDR 0x20000000u
#define TIMER_HI_ADDR 0x20000004u

#define NPC_FREQ_HZ 440000000ULL

// ==========================================
// Get elapsed time since simulation starts
// Unit: microseconds
// ==========================================

static uint64_t get_time() {
    return npc_cycle / (NPC_FREQ_HZ / 1000000ULL);
}

// ==========================================
// Initialize PMEM and load binary program
// ==========================================

void pmem_init(const char *img) {

    memset(M, 0, sizeof(M));

    FILE *fp = fopen(img, "rb");

    if (fp == nullptr) {
        perror("Failed to open program image");
        exit(1);
    }

    fseek(fp, 0, SEEK_END);
    long size = ftell(fp);
    rewind(fp);

    if (size < 0 || (unsigned long)size > NPC_MEM_SIZE) {
        printf("Invalid program size: %ld bytes\n", size);
        fclose(fp);
        exit(1);
    }

    size_t read_size = fread(M, 1, (size_t)size, fp);

    if (read_size != (size_t)size) {
        printf("Failed to read program image\n");
        fclose(fp);
        exit(1);
    }

    fclose(fp);

    printf("[PMEM] Program loaded successfully!\n");
    printf("[PMEM] Base address : 0x%08x\n", PMEM_BASE);
    printf("[PMEM] Image size   : %ld bytes\n", size);
}

// ==========================================
// Check physical memory address
// ==========================================

static uint32_t pmem_offset(uint32_t addr) {

    if (addr < PMEM_BASE ||
        (uint64_t)addr >= (uint64_t)PMEM_BASE + NPC_MEM_SIZE) {

        printf("[PMEM] Address out of bounds: 0x%08x\n", addr);
        exit(1);
    }

    return addr - PMEM_BASE;
}

// ==========================================
// Read 32-bit word
// ==========================================

#define UART_TX_ADDR 0x10000000u
#define UART_STATUS_ADDR 0x10000004u

uint32_t pmem_read(uint32_t addr) {

    if (addr == UART_STATUS_ADDR) {
    	uart_status = (rand() & 0x07) == 0 ? 1 : 0;
	
	return uart_status;
    }

    if (addr == TIMER_LO_ADDR) return (uint32_t) (get_time() & 0xffffffffULL);

    if (addr == TIMER_HI_ADDR) return (uint32_t) (get_time() >> 32); 
  
    uint32_t offset = pmem_offset(addr & ~0x3u);

    if (offset > NPC_MEM_SIZE - 4) {
        printf("[PMEM] Invalid read address: 0x%08x\n", addr);
        exit(1);
    }

    return (uint32_t)M[offset]
         | ((uint32_t)M[offset + 1] << 8)
         | ((uint32_t)M[offset + 2] << 16)
         | ((uint32_t)M[offset + 3] << 24);
}

// ==========================================
// Write selected byte lanes
// ==========================================

#define UART_ADDR 0x10000000u

void pmem_write(
    uint32_t addr,
    uint32_t data,
    uint8_t wmask
) {

    if(addr  == UART_ADDR) {
    	fputc(data & 0xff, stderr);
	fflush(stderr);

	return;
    	
    }

    uint32_t offset = pmem_offset(addr & ~0x3u);

    if (offset > NPC_MEM_SIZE - 4) {
        printf("[PMEM] Invalid write address: 0x%08x\n", addr);
        exit(1);
    }

    for (int i = 0; i < 4; i++) {

        if (wmask & (1u << i)) {
            M[offset + i] = (data >> (8 * i)) & 0xff;
        }

    }
}
