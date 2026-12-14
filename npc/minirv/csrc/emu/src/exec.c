#include <stdio.h>
#include <stdlib.h>

#include "minirv.h"

// =============================
// Immediate sign extension
// =============================

int32_t sign_extend(uint32_t value, int bits) {
    uint32_t sign = 1u << (bits - 1);

    if (value & sign) {
        return (int32_t)((int64_t)value -
                         (INT64_C(1) << bits));
    }

    return (int32_t)value;
}

// =============================
// Execute ADDI
// =============================

void exec_addi(uint32_t inst) {
    uint32_t rd  = (inst >> 7)  & 0x1f;
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t imm = (inst >> 20) & 0xfff;

    // RV32E only supports x0-x15
    if (rd >= NR_GPR || rs1 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    int32_t simm = sign_extend(imm, 12);

    uint32_t result =
        cpu.gpr[rs1] + (uint32_t)simm;

    // x0 is hardwired to zero
    if (rd != 0) {
        cpu.gpr[rd] = result;
    }
}

// =============================
// Execute JALR
// =============================

void exec_jalr(uint32_t inst, uint32_t old_pc) {
    uint32_t rd  = (inst >> 7)  & 0x1f;
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t imm = (inst >> 20) & 0xfff;

    if (rd >= NR_GPR || rs1 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    int32_t simm = sign_extend(imm, 12);

    // Calculate jump target
    uint32_t target =
        (cpu.gpr[rs1] + (uint32_t)simm) & ~1u;

    // RV32I has 4-byte instruction alignment
    if (target & 0x3) {
        printf("Instruction address misaligned: 0x%08x\n",
               target);
        exit(1);
    }

    // Write return address
    if (rd != 0) {
        cpu.gpr[rd] = old_pc + 4;
    }   

    // Update PC
    cpu.pc = target;
}

// =============================
// Execute ADD
// =============================

void exec_add(uint32_t inst) {
    uint32_t rd  = (inst >> 7)  & 0x1f;
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t rs2 = (inst >> 20) & 0x1f;

    // RV32E only supports x0-x15
    if (rd >= NR_GPR ||
        rs1 >= NR_GPR ||
        rs2 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    uint32_t result =
        cpu.gpr[rs1] + cpu.gpr[rs2];

    // x0 is hardwired to zero
    if (rd != 0) {
        cpu.gpr[rd] = result;
    }
}

// =============================
// Execute LUI
// =============================

void exec_lui(uint32_t inst) {
    uint32_t rd = (inst >> 7) & 0x1f;

    if (rd >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    uint32_t imm = inst & 0xfffff000;

    if (rd != 0) {
        cpu.gpr[rd] = imm;
    }
}

// =============================
// Execut LW
// =============================

void exec_lw(uint32_t inst) {
    uint32_t rd  = (inst >> 7)  & 0x1f;
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t imm = (inst >> 20) & 0xfff;

    if (rd >= NR_GPR || rs1 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    // Sign-extend 12-bit immediate
    int32_t simm = sign_extend(imm, 12);

    // Calculate effective address
    uint32_t addr = cpu.gpr[rs1] + (uint32_t)simm;

    // Read 4 bytes from memory (Little-endian)
    uint32_t data =
        (uint32_t)mem_read8(addr) |
        ((uint32_t)mem_read8(addr + 1) << 8) |
        ((uint32_t)mem_read8(addr + 2) << 16) |
        ((uint32_t)mem_read8(addr + 3) << 24);

    // Write back to rd
    if (rd != 0) {
        cpu.gpr[rd] = data;
    }
}

// =============================
// Execute LBU
// =============================

void exec_lbu(uint32_t inst) {
    uint32_t rd  = (inst >> 7)  & 0x1f;
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t imm = (inst >> 20) & 0xfff;

    if (rd >= NR_GPR || rs1 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    int32_t simm = sign_extend(imm, 12);

    // Calculate effective address
    uint32_t addr = cpu.gpr[rs1] + (uint32_t)simm;

    // Read one byte and zero-extend to 32 bits
    uint32_t data = (uint32_t)mem_read8(addr);

    if (rd != 0) {
        cpu.gpr[rd] = data;
    }
}

// =============================
// Execute SW
// =============================

void exec_sw(uint32_t inst) {
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t rs2 = (inst >> 20) & 0x1f;

    // Extract S-type immediate
    uint32_t imm =
        (((inst >> 25) & 0x7f) << 5) |
        ((inst >> 7) & 0x1f);

    if (rs1 >= NR_GPR || rs2 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    int32_t simm = sign_extend(imm, 12);

    // Calculate effective address
    uint32_t addr = cpu.gpr[rs1] + (uint32_t)simm;

    // Get source register value
    uint32_t data = cpu.gpr[rs2];

    // Write 4 bytes to memory (Little-endian)
    mem_write8(addr,     data & 0xff);
    mem_write8(addr + 1, (data >> 8)  & 0xff);
    mem_write8(addr + 2, (data >> 16) & 0xff);
    mem_write8(addr + 3, (data >> 24) & 0xff);
}

// =============================
// Execute SB
// =============================

void exec_sb(uint32_t inst) {
    uint32_t rs1 = (inst >> 15) & 0x1f;
    uint32_t rs2 = (inst >> 20) & 0x1f;

    // Extract S-type immediate
    uint32_t imm =
        (((inst >> 25) & 0x7f) << 5) |
        ((inst >> 7) & 0x1f);

    if (rs1 >= NR_GPR || rs2 >= NR_GPR) {
        printf("Invalid RV32E register!\n");
        exit(1);
    }

    int32_t simm = sign_extend(imm, 12);

    // Calculate effective address
    uint32_t addr = cpu.gpr[rs1] + (uint32_t)simm;

    // Only write the lowest 8 bits
    uint8_t data = cpu.gpr[rs2] & 0xff;

    mem_write8(addr, data);
}

// =============================
// Execute EBREAK
// =============================

void exec_ebreak(void) {
    printf("\n");
    printf("================================\n");
    printf(" MiniRVEMU: EBREAK encountered!\n");
    printf(" Program execution finished.\n");
    printf("================================\n");
}

// =============================
// Execute one instruction
// =============================

int exec_once(void) {
    uint32_t old_pc = cpu.pc;

    // 1. Fetch
    uint32_t inst = fetch_inst();

    // 2. Default next PC
    cpu.pc = old_pc + 4;

    // 3. Decode and execute
    if ((inst & MASK_ADDI) == MATCH_ADDI) {
        exec_addi(inst);
    }
    else if ((inst & MASK_JALR) == MATCH_JALR) {
        exec_jalr(inst, old_pc);
    }
    else if ((inst & MASK_ADD) == MATCH_ADD) {
    	exec_add(inst);
    }
    else if ((inst & MASK_LUI) == MATCH_LUI) {
    	exec_lui(inst);
    }
    else if ((inst & MASK_LW) == MATCH_LW) {
        exec_lw(inst);
    }
    else if ((inst & MASK_LBU) == MATCH_LBU) {
        exec_lbu(inst);
    }
    else if ((inst & MASK_SW) == MATCH_SW) {
        exec_sw(inst);
    }
    else if ((inst & MASK_SB) == MATCH_SB) {
        exec_sb(inst);
    }
    else if ((inst & MASK_EBREAK) == MATCH_EBREAK) {
    	exec_ebreak();
	cpu.gpr[0] = 0;
	return 1;
    }
    else {
        printf("Invalid instruction: 0x%08x at PC 0x%08x\n",
               inst, old_pc);
        exit(1);
    }

    // 4. Keep x0 equal to zero
    cpu.gpr[0] = 0;
    return 0;
}

