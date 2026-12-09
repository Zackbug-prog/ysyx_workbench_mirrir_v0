#include <nvboard.h>
#include "Vtop.h"

#include <chrono>
#include <thread>
#include <cstdio>
#include <cstdint>

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

// Execute one complete clock cycle
static void single_cycle() {

    // Falling-to-rising transition
    dut.clk = 0;
    dut.eval();

    dut.clk = 1;
    dut.eval();

    // Update NVBoard after rising edge
    nvboard_update();

    // Complete the clock cycle
    dut.clk = 0;
    dut.eval();
}

int main() {

    // Initialize
    dut.clk = 0;
    dut.rst = 0;

    // Bind physical pins
    nvboard_bind_all_pins(&dut);

    // Initialize NVBoard
    nvboard_init();

    dut.eval();

    printf("================================\n");
    printf("       RV32I CPU + VGA\n");
    printf("================================\n");
    printf("CPU : Continuous Run\n");
    printf("VGA : Continuous Refresh\n");
    printf("NVBoard initialized.\n");
    printf("================================\n");

    uint64_t cycle_count = 0;

    // Yield to GUI every 10000 cycles
    const uint64_t YIELD_INTERVAL = 10000;

    while (1) {

        // Always execute CPU and VGA
        single_cycle();

        cycle_count++;

        // Periodically yield CPU to GUI
        if (cycle_count >= YIELD_INTERVAL) {

            cycle_count = 0;

            std::this_thread::sleep_for(
                std::chrono::milliseconds(1)
            );
        }
    }

    nvboard_quit();

    return 0;
}

