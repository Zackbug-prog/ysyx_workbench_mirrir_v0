
#include <cstdio>
#include <cstdint>
#include <cstdlib>

#include "Vtop.h"
#include "Vtop__Dpi.h"
#include "verilated.h"

#include "memory.h"
#include "minirv.h"

// ==========================================
// NPC simulation status
// ==========================================

static bool sim_end = false;

// Called by top.v through DPI-C when EBREAK is executed
void npc_trap() {
    sim_end = true;
}

// ==========================================
// Get NPC CPU state
// ==========================================

static void npc_get_state(Vtop *top, CPU_state *state) {

    // PC after current instruction
    state->pc = top->imem_addr;

    // Read x0-x15
    for (int i = 0; i < NR_GPR; i++) {

        top->debug_addr = i;
        top->eval();

        state->gpr[i] = top->debug_data;
    }

    // x0 is always zero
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
    CPU_state npc_state;

    // Get reference CPU state
    difftest_get_state(&ref_state);

    // Get NPC state
    npc_get_state(top, &npc_state);

    bool pass = true;

    // Compare PC
    if (ref_state.pc != npc_state.pc) {

        printf("\n[DiffTest] PC mismatch!\n");

        printf("Instruction PC : 0x%08x\n", inst_pc);
        printf("Instruction    : 0x%08x\n", inst);

        printf("REF PC         : 0x%08x\n", ref_state.pc);
        printf("NPC PC         : 0x%08x\n", npc_state.pc);

        pass = false;
    }

    // Compare general-purpose registers
    for (int i = 0; i < NR_GPR; i++) {

        if (ref_state.gpr[i] != npc_state.gpr[i]) {

            printf("\n[DiffTest] Register mismatch!\n");

            printf("Instruction PC : 0x%08x\n", inst_pc);
            printf("Instruction    : 0x%08x\n", inst);

            printf("Register       : x%d\n", i);

            printf("REF value      : 0x%08x\n",
                   ref_state.gpr[i]);

            printf("NPC value      : 0x%08x\n",
                   npc_state.gpr[i]);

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

    return true;
}

// ==========================================
// Main
// ==========================================

#define UART_STATUS_ADDR 0x10000004u

#define TIMER_LO_ADDR 0x20000000u
#define TIMER_HI_ADDR 0x20000004u

uint64_t npc_cycle = 0;

int main(int argc, char **argv) {

    Verilated::commandArgs(argc, argv);

    // --------------------------------------
    // 1. Check program image
    // --------------------------------------

    if (argc < 2) {

        printf("Usage: %s <program.bin>\n", argv[0]);

        return 1;
    }

    const char *img = argv[1];

    // --------------------------------------
    // 2. Initialize MiniRVEMU reference model
    // --------------------------------------

    init_cpu();

    load_program(img);

    // --------------------------------------
    // 3. Initialize NPC physical memory
    // --------------------------------------

    pmem_init(img);

    // --------------------------------------
    // 4. Create NPC
    // --------------------------------------

    Vtop *top = new Vtop;

    top->clk = 0;
    top->reset = 1;

    top->imem_rdata = 0;
    top->dmem_rdata = 0;

    top->debug_addr = 0;

    // --------------------------------------
    // 5. Reset NPC
    // --------------------------------------

    top->eval();

    top->clk = 1;
    top->eval();

    top->clk = 0;
    top->eval();

    top->reset = 0;
    top->eval();

    printf("\n");
    printf("====================================\n");
    printf("     NPC + MiniRVEMU DiffTest\n");
    printf("====================================\n");

    printf("[NPC] Reset PC = 0x80000000\n");
    printf("[DiffTest] Reference model initialized.\n");
    printf("[DiffTest] Program: %s\n\n", img);

    // --------------------------------------
    // 6. Simulation loop
    // --------------------------------------

    const uint64_t MAX_CYCLES = 1000000000;

    npc_cycle = 0;

    int exit_code = 0;

    bool finished = false;

    while (npc_cycle < MAX_CYCLES && !finished) {

        // ==================================
        // Step 1: Clock low
        // ==================================

        top->clk = 0;
        top->eval();

        // ==================================
        // Step 2: NPC instruction fetch
        // ==================================

        uint32_t pc = top->imem_addr;

        uint32_t inst = pmem_read(pc);

        top->imem_rdata = inst;
        top->eval();

        // ==================================
        // Step 3: Check reference pre-state
        // ==================================

        CPU_state ref_before;

        difftest_get_state(&ref_before);

        if (ref_before.pc != pc) {

            printf("\n[DiffTest] Pre-execution PC mismatch!\n");

            printf("NPC PC = 0x%08x\n", pc);
            printf("REF PC = 0x%08x\n", ref_before.pc);

            exit_code = 1;
            break;
        }

        uint32_t ref_inst = fetch_inst();

        if (ref_inst != inst) {

            printf("\n[DiffTest] Instruction mismatch!\n");

            printf("PC       = 0x%08x\n", pc);
            printf("NPC INST = 0x%08x\n", inst);
            printf("REF INST = 0x%08x\n", ref_inst);

            exit_code = 1;
            break;
        }

        // ==================================
        // Step 4: NPC data memory read
        // ==================================

        if (top->dmem_re) {

            top->dmem_rdata = pmem_read(top->dmem_addr);

	    if (top->dmem_addr == UART_STATUS_ADDR) {
		    difftest_set_uart_status(top->dmem_rdata);
	    }
	    else if (top->dmem_addr == TIMER_LO_ADDR || top->dmem_addr == TIMER_HI_ADDR) {
		    difftest_set_timer_value(top->dmem_addr, top->dmem_rdata);
    	    }
        }else {
            top->dmem_rdata = 0;
        }

        top->eval();

        // ==================================
        // Step 5: Check illegal instruction
        // ==================================

        if (top->illegal) {

            printf("\n[NPC] Illegal instruction!\n");

            printf("PC   = 0x%08x\n", pc);
            printf("INST = 0x%08x\n", inst);

            exit_code = 1;
            break;
        }

        // ==================================
        // Step 6: NPC data memory write
        // ==================================

        if (top->dmem_we) {

            pmem_write(
                top->dmem_addr,
                top->dmem_wdata,
                top->dmem_wmask
            );
        }

        // ==================================
        // Step 7: NPC executes one instruction
        // ==================================

        top->clk = 1;
        top->eval();

        // ==================================
        // Step 8: Reference executes one instruction
        // ==================================

        int ref_result = exec_once();

        if (ref_result != 0 && ref_result != 1) {

            printf("\n[DiffTest] Invalid reference result: %d\n",
                   ref_result);

            exit_code = 1;
            break;
        }

        bool ref_halted = (ref_result == 1);

        npc_cycle++;

	if (npc_cycle % 100000000ULL == 0) {
    printf("[NPC] Progress: %lu / %lu instructions\n",
           (unsigned long)npc_cycle,
           (unsigned long)MAX_CYCLES);
    fflush(stdout);
}

        // ==================================
        // Step 9: Compare CPU states
        // ==================================

        if (!difftest_check(top, pc, inst)) {

            exit_code = 1;
            break;
        }

        // ==================================
        // Step 10: Compare EBREAK status
        // ==================================

        if (sim_end != ref_halted) {

            printf("\n[DiffTest] EBREAK status mismatch!\n");

            printf("NPC halted = %d\n", sim_end);
            printf("REF halted = %d\n", ref_halted);

            exit_code = 1;
            break;
        }

        // ==================================
        // Step 11: Both CPUs executed EBREAK
        // ==================================

        if (sim_end && ref_halted) {

            printf("\n");
            printf("====================================\n");
            printf("       DIFFTEST COMPLETED\n");
            printf("====================================\n");

            // Read a0 = x10
            top->debug_addr = 10;
            top->eval();

            uint32_t a0 = top->debug_data;

            printf("\n");

            if (a0 == 0) {

                printf("====================================\n");
                printf("          HIT GOOD TRAP\n");
                printf("          a0 = 0x%08x\n", a0);
                printf("====================================\n");

                exit_code = 0;

            } else {

                printf("====================================\n");
                printf("          HIT BAD TRAP\n");
                printf("          a0 = 0x%08x\n", a0);
                printf("====================================\n");

                exit_code = 1;
            }

            printf("[NPC] Total executed instructions: %lu\n",
                   (unsigned long)npc_cycle);

            finished = true;
            break;
        }
    }

    // --------------------------------------
    // 7. Timeout
    // --------------------------------------

    if (!finished && npc_cycle >= MAX_CYCLES) {

        printf("\n[DiffTest] Simulation timeout!\n");

        exit_code = 1;
    }

    // --------------------------------------
    // 8. Finish
    // --------------------------------------

    top->final();

    delete top;

    return exit_code;
}

