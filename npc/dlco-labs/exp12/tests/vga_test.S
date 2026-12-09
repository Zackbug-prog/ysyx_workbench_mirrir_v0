.section .text
.globl _start

_start:
    # VGA 显存基地址
    lui  t0, 0x00200

    

loop:
    jal  zero, loop
