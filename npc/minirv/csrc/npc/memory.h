#ifndef MEMORY_H
#define MEMORY_H

#include <cstdint>

#define PMEM_BASE 0x80000000u
#define NPC_MEM_SIZE (128 * 1024 * 1024)

extern uint64_t npc_cycle;

void pmem_init(const char *img);

uint32_t pmem_read(uint32_t addr);

void pmem_write(
    uint32_t addr,
    uint32_t data,
    uint8_t wmask
);

#endif

