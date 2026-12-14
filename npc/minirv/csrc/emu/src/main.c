#include <stdio.h>
#include <inttypes.h>
#include "minirv.h"

// Print CPU state
void print_cpu(void) {
    printf("PC = 0x%08" PRIx32 "\n", cpu.pc);
    
    for (int i = 0; i <= 12; i++) {
        printf("x%d = 0x%08" PRIx32
               "  (%" PRId32 ")\n",
               i, cpu.gpr[i],
               (int32_t)cpu.gpr[i]);
    }
    printf("------------------------\n");
}

void print_memory(uint32_t addr, int len) {
    printf("\nMemory [0x%08x]:\n", addr);

    for (int i = 0; i < len; i++) {
        printf("M[0x%08x] = 0x%02x\n",
               addr + i, mem_read8(addr + i));
    }

    printf("-----------------------------\n");
}

int main(void) {
    // Initialize CPU
    init_cpu();

    // Load test program into memory
    load_program();

    // Execute 6 instructions
    while (1) {

        int halt = exec_once();

        print_cpu();
	
	if(halt) {
		printf("MinirvEMU stopped normally.\n");
		break;
	}
    }

    print_memory(0x100, 8);

    return 0;
}

