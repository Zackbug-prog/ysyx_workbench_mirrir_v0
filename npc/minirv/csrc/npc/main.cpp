
#include <cstdio>
#include <cstdint>

#include "Vtop.h"
#include "Vtop__Dpi.h"
#include "verilated.h"

#include "memory.h"
#include "minirv.h"

// ==========================================
// DPI-C: EBREAK notification
// ==========================================

static bool sim_end = false;

void npc_trap() {
    printf("\n[NPC] EBREAK detected!\n");
    sim_end = true;
}

// ==========================================
// Get NPC CPU state
// ==========================================

static void npc_get_state(Vtop *top, CPU_state *state) {

    // Get PC after current instruction
    state->pc = top->imem_addr;

    // Get x0-x15
    for (int i = 0; i < 16; i++) {

        top->debug_addr = i;
        top->eval();

        state->gpr[i] = top->debug_data;
    }

    state->gpr[0] = 0;
}

// ==========================================
// Differential Testing
// ==========================================

static bool difftest_check(
    Vtop *top,
    uint32_t inst_pc,
    uint32_t inst
) {

    CPU_state ref_state;
    CPU_state dut_state;

    // Get MiniRVEMU state
    difftest_get_state(&ref_state);

    // Get NPC state
    npc_get_state(top, &dut_state);

    bool pass = true;

    // Compare PC
    if (ref_state.pc != dut_state.pc) {

        printf("\n[DiffTest] PC mismatch!\n");

        printf("Instruction PC : 0x%08x\n", inst_pc);
        printf("Instruction    : 0x%08x\n", inst);

        printf("REF PC         : 0x%08x\n", ref_state.pc);
        printf("NPC PC         : 0x%08x\n", dut_state.pc);

        pass = false;
    }

    // Compare general-purpose registers
    for (int i = 0; i < 16; i++) {

        if (ref_state.gpr[i] != dut_state.gpr[i]) {

            printf("\n[DiffTest] Register mismatch!\n");

            printf("Instruction PC : 0x%08x\n", inst_pc);
            printf("Instruction    : 0x%08x\n", inst);

            printf("Register       : x%d\n", i);

            printf("REF value      : 0x%08x\n",
                   ref_state.gpr[i]);

            printf("NPC value      : 0x%08x\n",
                   dut_state.gpr[i]);

            pass = false;
        }
    }

    if (!pass) {

        printf("\n");
        printf("====================================\n");
        printf("         DIFFTEST FAILED\n");
        printf("====================================\n");

        return false;
    }

    printf("[DiffTest] PASS: PC = 0x%08x\n", inst_pc);

    return true;
}

// ==========================================
// Main
// ==========================================

int main(int argc, char **argv) {

    Verilated::commandArgs(argc, argv);

    // --------------------------------------
    // 1. Initialize MiniRVEMU reference model
    // --------------------------------------

    init_cpu();
    load_program();

    // --------------------------------------
    // 2. Initialize NPC memory
    // --------------------------------------

    pmem_init();

    // --------------------------------------
    // 3. Create NPC
    // --------------------------------------

    Vtop *top = new Vtop;

    top->clk = 0;
    top->reset = 1;

    top->imem_rdata = 0;
    top->dmem_rdata = 0;

    top->debug_addr = 0;

    // --------------------------------------
    // 4. Reset NPC
    // --------------------------------------

    top->eval();

    top->clk = 1;
    top->eval();

    top->clk = 0;
    top->eval();

    top->reset = 0;
    top->eval();

    printf("\nNPC + MiniRVEMU DiffTest started.\n\n");

    // --------------------------------------
    // 5. Simulation loop
    // --------------------------------------

    const int MAX_CYCLES = 100;

    int cycle = 0;
    int exit_code = 0;

    bool ref_halted = false;

    while (cycle < MAX_CYCLES && !sim_end) {

        // Step 1: Clock low
        top->clk = 0;
        top->eval();

        // Step 2: Fetch instruction
        uint32_t pc = top->imem_addr;

        uint32_t inst = pmem_read(pc);

        top->imem_rdata = inst;
        top->eval();

        // Step 3: Data memory read
        if (top->dmem_re) {

            top->dmem_rdata = pmem_read(top->dmem_addr);

        } else {

            top->dmem_rdata = 0;
        }

        top->eval();

        // Step 4: Check illegal instruction
        if (top->illegal) {

            printf("\n[NPC] Illegal instruction!\n");
            printf("PC   = 0x%08x\n", pc);
            printf("INST = 0x%08x\n", inst);

            exit_code = 1;
            break;
        }

        // Step 5: NPC memory write
        if (top->dmem_we) {

            pmem_write(
                top->dmem_addr,
                top->dmem_wdata,
                top->dmem_wmask
            );
        }

        // Step 6: NPC executes instruction
        top->clk = 1;
        top->eval();

        // Step 7: MiniRVEMU executes the same instruction
        int ref_result = exec_once();

        if (ref_result < 0 || ref_result > 1) {

            printf("[DiffTest] Invalid reference model result!\n");

            exit_code = 1;
            break;
        }

        ref_halted = (ref_result == 1);

        // Step 8: Compare CPU states
        if (!difftest_check(top, pc, inst)) {

            exit_code = 1;
            break;
        }

        // Step 9: Compare EBREAK status
        if (sim_end != ref_halted) {

            printf("\n[DiffTest] EBREAK status mismatch!\n");

            printf("NPC halted: %d\n", sim_end);
            printf("REF halted: %d\n", ref_halted);

            exit_code = 1;
            break;
        }

        cycle++;

        // Both models executed EBREAK successfully
        if (sim_end && ref_halted) {

            printf("\n====================================\n");
            printf("       DIFFTEST COMPLETED\n");
            printf("====================================\n");

            break;
        }

        // Step 10: Clock falling edge
        top->clk = 0;
        top->eval();
    }

    // --------------------------------------
    // 6. Timeout check
    // --------------------------------------

    if (!sim_end && cycle == MAX_CYCLES) {

        printf("\n[DiffTest] Simulation timeout!\n");

        exit_code = 1;
    }

    printf("\nTotal executed instructions: %d\n", cycle);

    // --------------------------------------
    // 7. Finish
    // --------------------------------------

    top->final();
    delete top;

    return exit_code;
}

