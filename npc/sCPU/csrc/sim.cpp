
#include <nvboard.h>
#include "Vtop.h"

#include <cstdio>
#include <cstdint>

#include "semu/semu.h"
#include "semu/difftest.h"

void nvboard_bind_all_pins(Vtop *top);

static Vtop *top = nullptr;

static constexpr int MAX_INSTRUCTIONS = 34;

// ========================================
// DUT: execute one clock cycle
// ========================================

static void dut_single_cycle() {

    top->clk = 0;
    top->eval();

    // Rising edge: execute one instruction
    top->clk = 1;
    top->eval();

    // Falling edge
    top->clk = 0;
    top->eval();

    nvboard_update();
}

// ========================================
// Get DUT GPR
// ========================================

static void dut_get_regs(uint8_t *regs) {

    regs[0] = top->debug_r0;
    regs[1] = top->debug_r1;
    regs[2] = top->debug_r2;
    regs[3] = top->debug_r3;
}

// ========================================
// Reset DUT and REF
// ========================================

static void system_reset() {

    // Reset REF
    semu_reset();

    // Reset DUT
    top->BTN = 0x04;
    top->clk = 0;
    top->eval();

    // At least one rising edge
    dut_single_cycle();

    // Release reset
    top->BTN = 0x00;
    top->clk = 0;
    top->eval();

    nvboard_update();

    printf("[RESET] DUT and REF reset completed.\n");
}

// ========================================
// Automatic DiffTest
// ========================================

static bool difftest_run() {

    uint8_t dut_regs[GPR_NUM];

    uint8_t *ref_regs = ref_get_regs();

    printf("\n====================================\n");
    printf("       sCPU AUTOMATIC DIFFTEST\n");
    printf("====================================\n");

    for (int i = 0; i < MAX_INSTRUCTIONS; i++) {

        uint8_t pc_before = top->debug_pc;
        uint8_t inst = top->debug_inst;

        // 1. Execute DUT
        dut_single_cycle();

        // 2. Execute REF
        if (!semu_step()) {

            printf("[ERROR] REF execution failed at step %d\n",
                   i + 1);

            return false;
        }

        // 3. Get DUT GPR
        dut_get_regs(dut_regs);

        // 4. Get DUT PC
        uint8_t dut_pc = top->debug_pc;

        // 5. Get REF PC
        uint8_t ref_pc = ref_get_pc();

        // 6. Compare PC and GPR
        bool pass = check_regs(
            dut_pc,
            dut_regs,
            ref_pc,
            ref_regs
        );

        if (!pass) {

            printf("\n[DIFFTEST] FAIL at step %d\n", i + 1);
            printf("Instruction PC = 0x%02X\n", pc_before);
            printf("Instruction    = 0x%02X\n", inst);
            printf("Simulation stopped.\n");

            return false;
        }

        // 7. Print execution result
        printf(
            "[STEP %02d] "
            "PC=%02X -> %02X "
            "INST=%02X "
            "R0=%02X R1=%02X R2=%02X R3=%02X "
            "DIFF=PASS\n",

            i + 1,
            pc_before,
            dut_pc,
            inst,
            dut_regs[0],
            dut_regs[1],
            dut_regs[2],
            dut_regs[3]
        );
    }

    return true;
}

// ========================================
// Check final result
// ========================================

static bool check_result() {

    printf("\n====================================\n");
    printf("             FINAL RESULT\n");
    printf("====================================\n");

    printf("PC = %02X\n", top->debug_pc);

    printf("R0 = %u\n", (unsigned int)top->debug_r0);
    printf("R1 = %u\n", (unsigned int)top->debug_r1);
    printf("R2 = %u\n", (unsigned int)top->debug_r2);
    printf("R3 = %u\n", (unsigned int)top->debug_r3);

    printf("LED = %02X\n", (unsigned int)(top->LEDR & 0xFF));

    if (top->debug_r1 == 55 &&
        top->debug_r0 == 11 &&
        top->debug_r2 == 1 &&
        top->debug_r3 == 11 &&
        top->debug_pc == 7) {

        printf("\n[RESULT] 1+2+...+10 = 55\n");
        printf("[DIFFTEST] ALL PASS\n");

        return true;
    }

    printf("\n[RESULT] FAILED!\n");

    return false;
}

// ========================================
// Main
// ========================================

int main(int argc, char **argv) {

    printf("====================================\n");
    printf("          sCPU + sEMU\n");
    printf("          DIFFTEST START\n");
    printf("====================================\n");

    // Initialize DUT
    top = new Vtop;

    top->clk = 0;
    top->SW = 0;
    top->BTN = 0;

    top->eval();

    // Initialize REF
    semu_init();

    // Initialize NVBoard
    nvboard_bind_all_pins(top);
    nvboard_init();

    // Reset both DUT and REF
    system_reset();

    // Automatic DiffTest
    bool diff_pass = difftest_run();

    // Check final result
    bool result_pass = false;

    if (diff_pass) {
        result_pass = check_result();
    }

    printf("\n====================================\n");

    if (diff_pass && result_pass) {
        printf("          TEST SUCCESS\n");
    } else {
        printf("          TEST FAILED\n");
    }

    printf("====================================\n");

    nvboard_update();
    nvboard_quit();

    top->final();

    delete top;

    return (diff_pass && result_pass) ? 0 : 1;
}

