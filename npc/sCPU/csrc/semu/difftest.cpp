#include <cstdio>
#include <cstdint>

#include "semu.h"

// ========================================
// DiffTest: compare PC and GPR
// ========================================

bool check_regs(
    uint8_t dut_pc,
    const uint8_t *dut_regs,
    uint8_t ref_pc,
    const uint8_t *ref_regs
) {

    bool diff = false;

    // Compare PC
    if (dut_pc != ref_pc) {

        printf("\n[DIFF] PC mismatch!\n");

        printf("DUT PC = 0x%02X\n", dut_pc);
        printf("REF PC = 0x%02X\n", ref_pc);

        diff = true;
    }

    // Compare GPR
    for (int i = 0; i < GPR_NUM; i++) {

        if (dut_regs[i] != ref_regs[i]) {

            printf(
                "[DIFF] R%d mismatch: "
                "DUT = 0x%02X, REF = 0x%02X\n",
                i,
                dut_regs[i],
                ref_regs[i]
            );

            diff = true;
        }
    }

    if (diff) {

        printf("\n========== DIFFTEST FAILED ==========\n");

        printf("DUT: PC=%02X\n", dut_pc);

        for (int i = 0; i < GPR_NUM; i++) {
            printf("DUT R%d = %02X\n", i, dut_regs[i]);
        }

        printf("\nREF: PC=%02X\n", ref_pc);

        for (int i = 0; i < GPR_NUM; i++) {
            printf("REF R%d = %02X\n", i, ref_regs[i]);
        }

        printf("=====================================\n");

        return false;
    }

    return true;
}

