
#include <nvboard.h>
#include "Vtop.h"

#include <chrono>
#include <thread>
#include <cstdio>

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

// 执行一个完整的 CPU 时钟周期
// CPU 的 PC 在下降沿更新，因此必须产生完整的高低电平
static void single_cycle() {

    // 上升沿
    dut.clk = 1;
    dut.eval();

    // 下降沿：CPU 更新 PC，IMem 更新指令
    dut.clk = 0;
    dut.eval();
}

int main() {

    // 初始化时钟和复位
    dut.clk = 0;
    dut.rst = 0;

    // 绑定开发板引脚
    nvboard_bind_all_pins(&dut);

    // 初始化 NVBoard
    nvboard_init();

    dut.eval();

    printf("================================\n");
    printf("       RV32I CPU - NVBoard\n");
    printf("================================\n");
    printf("BTNU : Reset\n");
    printf("BTNC : Single Step\n");
    printf("SW0  : Continuous Run\n");
    printf("SW[5:1] : Register Selection\n");
    printf("================================\n");

    bool last_step = false;

    while (1) {

        // 更新开发板输入和显示
        nvboard_update();

        // SW0：连续运行模式
        bool run_mode = (dut.sw & 0x01) != 0;

        // BTNC：单步按键
        bool step_pressed = ((dut.btn >> 2) & 0x01) != 0;

        if (run_mode) {

            // 连续运行
            single_cycle();

            // 刷新开发板显示
            nvboard_update();

            // 控制仿真速度，避免刷新过快
            std::this_thread::sleep_for(
                std::chrono::milliseconds(1)
            );

        } else {

            // 单步模式：只检测按键上升沿
            if (step_pressed && !last_step) {

                single_cycle();

                nvboard_update();

                printf("PC = %08x\n",
                       static_cast<unsigned int>(dut.ledr));
            }

            last_step = step_pressed;

            // 避免空转占用全部 CPU
            std::this_thread::sleep_for(
                std::chrono::milliseconds(1)
            );
        }
    }

    nvboard_quit();

    return 0;
}

