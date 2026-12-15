#ifndef MINIRV_H
#define MINIRV_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif


// =============================
// MiniRV ISA configuration
// =============================

#define XLEN       32
#define NR_GPR     16
#define MEM_SIZE   (128 * 1024 * 1024)
#define PMEM_BASE  0x80000000u

// =============================
// Instruction encoding
// =============================

// ADDI
#define MATCH_ADDI  0x00000013
#define MASK_ADDI   0x0000707f

// JALR
#define MATCH_JALR  0x00000067
#define MASK_JALR   0x0000707f

// ADD
#define MATCH_ADD   0x00000033
#define MASK_ADD    0xfe00707f

// LUI
#define MATCH_LUI   0x00000037
#define MASK_LUI    0x0000007f

// LW
#define MATCH_LW   0x00002003
#define MASK_LW    0x0000707f

// LBU
#define MATCH_LBU  0x00004003
#define MASK_LBU   0x0000707f

// SW
#define MATCH_SW   0x00002023
#define MASK_SW    0x0000707f

// SB
#define MATCH_SB   0x00000023
#define MASK_SB    0x0000707f

//EBREAK
#define MATCH_EBREAK 0x00100073
#define MASK_EBREAK  0xffffffff

// =============================
// CPU state
// =============================

typedef struct {
    uint32_t pc;
    uint32_t gpr[NR_GPR];
} CPU_state;

// =============================
// Global variables
// =============================

extern CPU_state cpu;
extern uint8_t M[MEM_SIZE];

// =============================
// CPU functions
// =============================

void init_cpu(void);

// =============================
// Memory functions
// =============================

void load_program(const char *img);
void difftest_get_state(CPU_state *state);
uint32_t fetch_inst(void);

uint8_t mem_read8(uint32_t addr);
void mem_write8(uint32_t addr, uint8_t data);

// =============================
// Instruction functions
// =============================

int32_t sign_extend(uint32_t value, int bits);

void exec_addi(uint32_t inst);
void exec_jalr(uint32_t inst, uint32_t old_pc);
void exec_add(uint32_t inst);
void exec_lui(uint32_t inst);
// load and store
void exec_lw(uint32_t inst);
void exec_lbu(uint32_t inst);
void exec_sw(uint32_t inst);
void exec_sb(uint32_t inst);
int exec_once(void);
void exec_ebreak(void);
// =============================
// Debug functions
// =============================

void print_cpu(void);
// ==========================
// DiffTest
// ==========================

void difftest_get_state(CPU_state *state);
void difftest_set_uart_status(uint32_t status);
void difftest_set_timer_value(uint32_t addr, uint32_t value);

#ifdef __cplusplus
}
#endif

#endif 

