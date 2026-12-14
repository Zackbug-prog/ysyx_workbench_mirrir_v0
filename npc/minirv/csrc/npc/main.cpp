#include <cstdio>
#include <cstdint>
#include <cstdlib>

#include "Vtop.h"
#include "Vtop__Dpi.h"
#include "verilated.h"

#include "memory.h"

// ==========================================
// NPC simulation status
// ==========================================

static bool sim_end = false;

void npc_trap() {

    printf("\n");
    printf("====================================\n");
    printf("       NPC EBREAK DETECTED\n");
    printf("       Program execution finished\n");
    printf("====================================\n");

    sim_end = true;
}

// ==========================================
// Main
// ==========================================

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
    // 2. Initialize physical memory
    // --------------------------------------

    pmem_init(img);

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

    printf("\n[NPC] Simulation started.\n");
    printf("[NPC] Reset PC = 0x80000000\n\n");

    // --------------------------------------
    // 5. Simulation loop
    // --------------------------------------

    const uint64_t MAX_CYCLES = 10000000;

    uint64_t cycle = 0;

    int exit_code = 0;

    while (cycle < MAX_CYCLES && !sim_end) {

        // Step 1: Clock low
        top->clk = 0;
        top->eval();

        // Step 2: Instruction fetch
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

        // Step 5: Data memory write
        if (top->dmem_we) {

            pmem_write(
                top->dmem_addr,
                top->dmem_wdata,
                top->dmem_wmask
            );
        }

        // Step 6: Execute instruction
	//
        top->clk = 1;
        top->eval();
	
        cycle++;

        // Step 7: Finish if EBREAK
        if (sim_end) {
	    top->debug_addr = 10;
	    top->eval();

	    uint32_t a0 = top->debug_data;
	    printf("\n");

	    if(a0 == 0){
	    	printf("good trap\n");
		printf("          a0 = 0x%08x\n", a0);
		exit_code = 0;
	    }else{
	    	printf("bad trap\n");
		printf("          a0 = 0x%08x\n", a0);
		exit_code = 1;
	    }
            printf("[NPC] Total executed cycles: %lu\n",
                   (unsigned long)cycle);
            break;
        }

    }

    // --------------------------------------
    // 6. Timeout
    // --------------------------------------

    if (!sim_end && cycle == MAX_CYCLES) {

        printf("\n[NPC] Simulation timeout!\n");

        exit_code = 1;
    }

    // --------------------------------------
    // 7. Finish
    // --------------------------------------

    top->final();

    delete top;

    return exit_code;
}
