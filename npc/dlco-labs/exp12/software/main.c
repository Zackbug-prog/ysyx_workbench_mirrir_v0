#include <stdint.h>

#define VGA_BASE 0x00200000u

int main(void)
{
    volatile uint8_t *vga =
        (volatile uint8_t *)VGA_BASE;

    // 将第一个字符 H 修改为 X
    vga[0] = 'X';

    // 程序持续运行
    while (1) {
        __asm__ volatile ("nop");
    }

    return 0;
}
