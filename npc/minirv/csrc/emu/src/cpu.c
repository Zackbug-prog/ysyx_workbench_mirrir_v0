#include "minirv.h"
#include <stddef.h>
CPU_state cpu;

void init_cpu(void) {
    cpu.pc = PMEM_BASE;

    for (int i = 0; i < NR_GPR; i++) {
        cpu.gpr[i] = 0;
    }
}


void difftest_get_state(CPU_state *state) {
	if (state == NULL) return;

	state->pc = cpu.pc;
	for(int i = 0; i < NR_GPR; i++) {
		state->gpr[i] = cpu.gpr[i];
	}
	state->gpr[0] = 0;
}
