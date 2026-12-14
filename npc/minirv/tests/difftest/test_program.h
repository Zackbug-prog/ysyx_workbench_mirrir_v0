#ifndef DIFFTEST_PROGRAM_H
#define DIFFTEST_PROGRAM_H

#include <stdint.h>

static const uint32_t test_program[] = {
    0x00A00093,  // 0x00: addi x1, x0, 10
    0x01400113,  // 0x04: addi x2, x0, 20
    0x002081B3,  // 0x08: add  x3, x1, x2
    0x12345237,  // 0x0c: lui  x4, 0x12345
    0x10000313,  // 0x10: addi x6, x0, 256
    0x00032283,  // 0x14: lw   x5, 0(x6)
    0x00134383,  // 0x18: lbu  x7, 1(x6)
    0x00332223,  // 0x1c: sw   x3, 4(x6)
    0x00730123,  // 0x20: sb   x7, 2(x6)
    0x03000413,  // 0x24: addi x8, x0, 48
    0x000404E7,  // 0x28: jalr x9, 0(x8)
    0x06300513,  // 0x2c: addi x10, x0, 99 (跳过)
    0x00100073   // 0x30: ebreak
};

#define TEST_DATA_ADDR 0x100
#define TEST_DATA_WORD 0x12345678

#define TEST_PROGRAM_SIZE \
    (sizeof(test_program) / sizeof(test_program[0]))

#endif
