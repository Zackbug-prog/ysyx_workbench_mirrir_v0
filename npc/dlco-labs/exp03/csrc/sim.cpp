#include <nvboard.h>
#include "Vtop.h"

void nvboard_bind_all_pins(Vtop* top);

static Vtop dut;

int main() {

    nvboard_bind_all_pins(&dut);

    nvboard_init();

    while (1) {
        dut.eval();

        nvboard_update();
    }

    return 0;
}

