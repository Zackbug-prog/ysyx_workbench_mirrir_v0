
#include <nvboard.h>
#include "Vtop.h"

#include <chrono>
#include <thread>

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

// 执行一个完整的时钟周期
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

    // 初始化时钟
    dut.clk = 0;
    dut.eval();

    const auto interval = std::chrono::milliseconds(1);

    auto next_tick = std::chrono::steady_clock::now();

    while (1) {

        // 读取开关输入
        nvboard_update();

        // 执行一个时钟周期
        single_cycle();

        // 刷新输出
        nvboard_update();

        next_tick += interval;

        std::this_thread::sleep_until(next_tick);
    }

    return 0;
}

