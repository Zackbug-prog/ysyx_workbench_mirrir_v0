
#include <nvboard.h>
#include "Vtop.h"

#include <chrono>
#include <thread>

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

static void single_cycle() {
	dut.clk = 0;
	dut.eval();

	dut.clk = 1;
	dut.eval();
}

int main() {

    // 绑定 NVBoard 引脚
    nvboard_bind_all_pins(&dut);

    // 初始化 NVBoard
    nvboard_init();

    dut.clk = 0;
    dut.eval();

    const auto interval = std::chrono::milliseconds(1);

    auto next_tick = std::chrono::steady_clock::now();

    while (1) {
        nvboard_update();

	for(int i = 0; i < 1000; i++) single_cycle();

        next_tick += interval;

        std::this_thread::sleep_until(next_tick);
    }

    return 0;
}

