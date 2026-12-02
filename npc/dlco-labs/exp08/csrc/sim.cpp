
#include <nvboard.h>
#include "Vtop.h"

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

static void single_cycle() {
    dut.clk = 0;
    dut.eval();

    dut.clk = 1;
    dut.eval();

    // 每个时钟周期更新一次 NVBoard
    nvboard_update();
}

int main() {
    nvboard_bind_all_pins(&dut);

    nvboard_init();

    dut.clk = 0;
    dut.eval();

    while (1) {
        single_cycle();
    }

    nvboard_quit();
    return 0;
}

