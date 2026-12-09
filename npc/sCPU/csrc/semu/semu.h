#ifndef __SEMU_H__
#define __SEMU_H__

#include <stdint.h>
#include <stdbool.h>

#define GPR_NUM 4

// sCPU architectural state
typedef struct {
    uint8_t pc;
    uint8_t gpr[GPR_NUM];
    bool halted;
} CPUState;

// Initialize reference model
void semu_init(void);

// Reset reference model
void semu_reset(void);

// Execute one instruction
// Return true if an instruction was executed.
// Return false if the CPU has halted.
bool semu_step(void);

//Get reference GPR
uint8_t *ref_get_regs(void);
//Get reference PC
uint8_t ref_get_pc(void);

// Get reference CPU state
const CPUState *semu_get_state(void);

#endif

