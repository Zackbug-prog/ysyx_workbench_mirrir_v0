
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

    // 绑定NVBoard引脚
    nvboard_bind_all_pins(&dut);

    // 初始化NVBoard
    nvboard_init();

    // 初始化时钟
    dut.clk = 0;
    dut.eval();

    // 系统时钟周期：1ms
    const auto interval = std::chrono::milliseconds(1);

    // 下一次时钟执行时间
    auto next_tick = std::chrono::steady_clock::now();

    while (1) {

        // 每10个周期刷新一次NVBoard
        for (int i = 0; i < 10; i++) {

            // 执行一个时钟周期
            single_cycle();

            // 计算下一次时钟时间
            next_tick += interval;

            // 等待1ms
            std::this_thread::sleep_until(next_tick);
        }

        // 刷新NVBoard窗口
        nvboard_update();
    }

    return 0;
}

