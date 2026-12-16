#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>

#include "Vtop.h"
#include "Vtop__Dpi.h"
#include "verilated.h"

#include "memory.h"
#include "minirv.h"

static bool sim_end = false;
static bool inst_committed = false;

extern "C" void npc_commit() {
    inst_committed = true;
}

extern "C" void npc_trap() {
    sim_end = true;
}

// memory.h declares npc_cycle with external linkage.
uint64_t npc_cycle = 0;
uint64_t npc_inst  = 0;

#define UART_STATUS_ADDR 0x10000004u
#define TIMER_LO_ADDR    0x20000000u
#define TIMER_HI_ADDR    0x20000004u

struct PendingRequest {
    bool pending = false;
    bool wen = false;
    uint32_t addr = 0;
    uint32_t wdata = 0;
    uint8_t wmask = 0;
    uint32_t remaining = 0;
};

// One memory-side LFSR. IFU and LSU have their own request-side LFSRs
// in fetch.v and load_store.v. The CPU serializes the two ports.
static uint32_t mem_lfsr = 0xA5C31E27u;

static uint32_t lfsr_next(uint32_t &state) {
    // Same 32-bit Fibonacci recurrence used by the RTL LFSRs.
    const uint32_t feedback =
        ((state >> 31) ^ (state >> 21) ^
         (state >> 1)  ^ (state >> 0)) & 1u;
    state = (state << 1) | feedback;
    if (state == 0)
        state = 1;
    return state;
}

static uint32_t get_env_u32(const char *name, uint32_t default_value) {
    const char *value = std::getenv(name);
    if (value == nullptr || *value == '\0')
        return default_value;

    char *end = nullptr;
    unsigned long parsed = std::strtoul(value, &end, 10);
    if (end == value || *end != '\0' || parsed == 0) {
        std::fprintf(stderr,
                     "[Memory] Invalid %s='%s'; using %u\n",
                     name, value, default_value);
        return default_value;
    }
    return static_cast<uint32_t>(parsed);
}

static uint32_t memory_random_latency(uint32_t max_latency) {
    return 1u + (lfsr_next(mem_lfsr) % max_latency);
}

static void npc_get_state(Vtop *top, CPU_state *state) {
    state->pc = top->debug_pc;

    for (int i = 0; i < NR_GPR; i++) {
        top->debug_addr = i;
        top->eval();
        state->gpr[i] = top->debug_data;
    }
    state->gpr[0] = 0;
}

static bool difftest_check(Vtop *top, uint32_t inst_pc, uint32_t inst) {
    CPU_state ref_state;
    CPU_state npc_state;

    difftest_get_state(&ref_state);
    npc_get_state(top, &npc_state);

    bool pass = true;

    if (ref_state.pc != npc_state.pc) {
        std::printf("\n[DiffTest] PC mismatch!\n");
        std::printf("Instruction PC : 0x%08x\n", inst_pc);
        std::printf("Instruction    : 0x%08x\n", inst);
        std::printf("REF PC         : 0x%08x\n", ref_state.pc);
        std::printf("NPC PC         : 0x%08x\n", npc_state.pc);
        pass = false;
    }

    for (int i = 0; i < NR_GPR; i++) {
        if (ref_state.gpr[i] != npc_state.gpr[i]) {
            std::printf("\n[DiffTest] Register mismatch!\n");
            std::printf("Instruction PC : 0x%08x\n", inst_pc);
            std::printf("Instruction    : 0x%08x\n", inst);
            std::printf("Register       : x%d\n", i);
            std::printf("REF value      : 0x%08x\n", ref_state.gpr[i]);
            std::printf("NPC value      : 0x%08x\n", npc_state.gpr[i]);
            pass = false;
        }
    }

    if (!pass)
        std::printf("\n========== DIFFTEST FAILED ==========\n");

    return pass;
}

static uint32_t read_data_memory(uint32_t addr) {
    const uint32_t data = pmem_read(addr);

    if (addr == UART_STATUS_ADDR) {
        difftest_set_uart_status(data);
    } else if (addr == TIMER_LO_ADDR || addr == TIMER_HI_ADDR) {
        difftest_set_timer_value(addr, data);
    }

    return data;
}

static void print_success(Vtop *top) {
    top->debug_addr = 10;
    top->eval();
    const uint32_t a0 = top->debug_data;

    std::printf("\n====================================\n");
    std::printf("       DIFFTEST COMPLETED\n");
    std::printf("====================================\n");

    if (a0 == 0)
        std::printf("          HIT GOOD TRAP\n");
    else
        std::printf("          HIT BAD TRAP\n");

    std::printf("          a0 = 0x%08x\n", a0);
    std::printf("[NPC] Total committed instructions: %llu\n",
                (unsigned long long)npc_inst);
    std::printf("[NPC] Total clock cycles: %llu\n",
                (unsigned long long)npc_cycle);
    std::printf("[NPC] IPC: %.6f\n",
                npc_cycle ? (double)npc_inst / (double)npc_cycle : 0.0);
}

static void accept_request(PendingRequest &request,
                           bool wen,
                           uint32_t addr,
                           uint32_t wdata,
                           uint8_t wmask,
                           uint32_t max_latency,
                           bool instruction_port) {
    if (request.pending) {
        std::fprintf(stderr,
                     "[Memory] Duplicate request while port is pending\n");
        std::exit(2);
    }

    request.pending = true;
    request.wen = wen;
    request.addr = addr;
    request.wdata = wdata;
    request.wmask = wmask;
    request.remaining = memory_random_latency(max_latency);

    if (wen) {
        if (instruction_port) {
            std::fprintf(stderr, "[Memory] IFU cannot issue a write\n");
            std::exit(2);
        }
        // Store side effect occurs once, when the memory accepts the request.
        pmem_write(addr, wdata, wmask);
    }
}

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);

    if (argc < 2) {
        std::printf("Usage: %s <program.bin>\n", argv[0]);
        return 1;
    }

    const char *img = argv[1];

    init_cpu();
    load_program(img);
    pmem_init(img);

    // Memory-side response latency range: [1, NPC_MEM_MAX_LATENCY].
    const uint32_t mem_max_latency =
        get_env_u32("NPC_MEM_MAX_LATENCY", 20);

    PendingRequest ifu_pending;
    PendingRequest lsu_pending;

    Vtop *top = new Vtop;
    top->clk = 0;
    top->reset = 1;
    top->imem_rdata = 0;
    top->ifu_respValid = 0;
    top->lsu_rdata = 0;
    top->lsu_respValid = 0;
    top->debug_addr = 0;

    // Reset; reset cycles are excluded from IPC.
    top->eval();
    top->clk = 1;
    top->eval();
    top->clk = 0;
    top->eval();
    top->reset = 0;
    top->eval();

    std::printf("\n====================================\n");
    std::printf(" NPC + MiniRVEMU DiffTest (3-LFSR SimpleBus)\n");
    std::printf("====================================\n");
    std::printf("[Memory] Response latency range = 1..%u cycles\n",
                mem_max_latency);
    std::printf("[IFU] Request latency range = 1..8 cycles (RTL LFSR)\n");
    std::printf("[LSU] Request latency range = 1..8 cycles (RTL LFSR)\n");
    std::printf("[DiffTest] Program: %s\n\n", img);

    const uint64_t MAX_CYCLES = 1000000000ULL;
    int exit_code = 0;
    bool finished = false;

    npc_cycle = 0;
    npc_inst = 0;
    sim_end = false;
    inst_committed = false;

    while (npc_cycle < MAX_CYCLES && !finished) {
        // Falling edge: inspect request outputs.
        top->clk = 0;
        top->ifu_respValid = 0;
        top->lsu_respValid = 0;
        top->eval();

        const bool ifu_req = top->ifu_reqValid;
        const bool lsu_req = top->lsu_reqValid;

        // This CPU is intentionally sequential; no two outstanding requests.
        if (ifu_req && lsu_req) {
            std::fprintf(stderr,
                         "[Bus] IFU and LSU requests asserted simultaneously\n");
            exit_code = 1;
            break;
        }

        if (ifu_req && ifu_pending.pending) {
            std::fprintf(stderr, "[IFU] Duplicate request while pending\n");
            exit_code = 1;
            break;
        }
        if (lsu_req && lsu_pending.pending) {
            std::fprintf(stderr, "[LSU] Duplicate request while pending\n");
            exit_code = 1;
            break;
        }

        const bool accept_ifu = ifu_req;
        const bool accept_lsu = lsu_req;

        if (accept_ifu) {
            accept_request(ifu_pending, false, top->imem_addr,
                           0, 0, mem_max_latency, true);
        }
        if (accept_lsu) {
            accept_request(lsu_pending, top->lsu_wen, top->lsu_addr,
                           top->lsu_wdata, top->lsu_wmask,
                           mem_max_latency, false);
        }

        // Prepare a response only for a previously accepted request.
        bool ifu_response = false;
        bool lsu_response = false;

        if (ifu_pending.pending && !accept_ifu &&
            ifu_pending.remaining == 1) {
            ifu_response = true;
            top->imem_rdata = pmem_read(ifu_pending.addr);
            top->ifu_respValid = 1;
        }

        if (lsu_pending.pending && !accept_lsu &&
            lsu_pending.remaining == 1) {
            lsu_response = true;
            top->lsu_respValid = 1;

            if (lsu_pending.wen) {
                top->lsu_rdata = 0;
            } else {
                top->lsu_rdata = read_data_memory(lsu_pending.addr);
            }
        }

        // Decrement outstanding response timers once per CPU cycle.
        if (ifu_pending.pending && !accept_ifu && !ifu_response &&
            ifu_pending.remaining > 1)
            --ifu_pending.remaining;

        if (lsu_pending.pending && !accept_lsu && !lsu_response &&
            lsu_pending.remaining > 1)
            --lsu_pending.remaining;

        // Drive response/data before the active edge.
        top->eval();

        const bool executing = top->inst_valid;
        const uint32_t inst_pc = top->debug_pc;
        const uint32_t inst = top->imem_rdata;

        if (executing) {
            CPU_state ref_before;
            difftest_get_state(&ref_before);

            if (ref_before.pc != inst_pc) {
                std::printf("\n[DiffTest] Pre-execution PC mismatch: "
                            "NPC=0x%08x REF=0x%08x\n",
                            inst_pc, ref_before.pc);
                exit_code = 1;
                break;
            }

            const uint32_t ref_inst = fetch_inst();
            if (ref_inst != inst) {
                std::printf("\n[DiffTest] Instruction mismatch at "
                            "PC=0x%08x: NPC=0x%08x REF=0x%08x\n",
                            inst_pc, inst, ref_inst);
                exit_code = 1;
                break;
            }

            if (top->illegal) {
                std::printf("\n[NPC] Illegal instruction at "
                            "PC=0x%08x INST=0x%08x\n",
                            inst_pc, inst);
                exit_code = 1;
                break;
            }
        }

        // Rising edge: CPU accepts request/response and advances state.
        inst_committed = false;
        top->clk = 1;
        top->eval();
        ++npc_cycle;

        // Newly accepted requests start their memory response timer now.
        if (accept_ifu) {
            // accept_request set pending and timer before this edge.
        }
        if (accept_lsu) {
            // Store was applied exactly once at acceptance.
        }

        if (ifu_response) {
            ifu_pending.pending = false;
            ifu_pending.remaining = 0;
        }
        if (lsu_response) {
            lsu_pending.pending = false;
            lsu_pending.remaining = 0;
        }

        // Original DPI-C Commit / DiffTest flow.
        if (inst_committed) {
            if (!executing) {
                std::fprintf(stderr,
                             "[DiffTest] Commit without valid instruction\n");
                exit_code = 1;
                break;
            }

            ++npc_inst;

            const int ref_result = exec_once();
            if (ref_result != 0 && ref_result != 1) {
                std::printf("[DiffTest] Invalid reference result: %d\n",
                            ref_result);
                exit_code = 1;
                break;
            }

            const bool ref_halted = (ref_result == 1);

            if (!difftest_check(top, inst_pc, inst)) {
                exit_code = 1;
                break;
            }

            if (sim_end != ref_halted) {
                std::printf("[DiffTest] EBREAK status mismatch: "
                            "NPC=%d REF=%d\n",
                            sim_end, ref_halted);
                exit_code = 1;
                break;
            }

            if (sim_end && ref_halted) {
                print_success(top);
                finished = true;
                break;
            }
        }

        if ((npc_cycle % 100000000ULL) == 0) {
            std::printf("[NPC] Progress: %llu cycles, %llu commits\n",
                        (unsigned long long)npc_cycle,
                        (unsigned long long)npc_inst);
            std::fflush(stdout);
        }
    }

    if (!finished && npc_cycle >= MAX_CYCLES) {
        std::printf("\n[DiffTest] Simulation timeout!\n");
        exit_code = 1;
    }

    top->final();
    delete top;
    return exit_code;
}

