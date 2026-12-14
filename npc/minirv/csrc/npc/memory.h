#ifndef MEMORY_H
#define MEMORY_H

#include <cstdint>

#define MEM_SIZE (1024 * 1024)

void pmem_init(void);

uint32_t pmem_read(uint32_t addr);

void pmem_write(
    uint32_t addr,
    uint32_t data,
    uint8_t wmask
);

#endif

