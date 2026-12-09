#ifndef __DIFFTEST_H__
#define __DIFFTEST_H__

#include <stdint.h>
#include <stdbool.h>

bool check_regs(
    uint8_t dut_pc,
    const uint8_t *dut_regs,
    uint8_t ref_pc,
    const uint8_t *ref_regs
);

#endif

