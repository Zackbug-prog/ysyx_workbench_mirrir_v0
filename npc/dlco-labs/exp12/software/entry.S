.section .text.init
.globl _start
.type _start, @function

_start:

    # =================================
    # 1. 初始化栈指针
    # RAM: 0x00100000 - 0x0011FFFF
    # Stack Top: 0x00120000
    # =================================

    lui sp, 0x120

    # =================================
    # 2. 清零 BSS 段
    # =================================

    la t0, _sbss
    la t1, _ebss

bss_loop:

    beq t0, t1, bss_done

    sb zero, 0(t0)

    addi t0, t0, 1

    jal zero, bss_loop

bss_done:

    # =================================
    # 3. 调用 C 语言 main()
    # =================================

    jal ra, main

program_end:

    # main 返回后停留在这里
    jal zero, program_end

.size _start, .-_start
