#include <iostream>
#include "Vtop.h"
#include "Vtop__Dpi.h"

void npc_trap() {
    std::cout << "[C++] EBREAK detected!" << std::endl;
}

int main(int argc, char** argv) {

    Verilated::commandArgs(argc, argv);

    Vtop* top = new Vtop;

    while (!Verilated::gotFinish()) {
        top->eval();
    }

    top->final();

    delete top;

    return 0;
}
