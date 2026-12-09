OUTPUT_ARCH(riscv)

ENTRY(_start)

/* =====================================
   Memory Layout
   ===================================== */

MEMORY
{
    IMEM (rx)  : ORIGIN = 0x00000000, LENGTH = 128K
    RAM  (rwx) : ORIGIN = 0x00100000, LENGTH = 128K
}

/* =====================================
   Sections
   ===================================== */

SECTIONS
{
    /* Instruction memory */

    . = ORIGIN(IMEM);

    .text :
    {
        . = ALIGN(4);

        KEEP(*(.text.init))

        *(.text)
        *(.text.*)

        *(.rodata)
        *(.rodata.*)

        . = ALIGN(4);

    } > IMEM


    /* Initialized data */

    .data :
    {
        . = ALIGN(4);

        _sdata = .;

        *(.data)
        *(.data.*)

        *(.sdata)
        *(.sdata.*)

        . = ALIGN(4);

        _edata = .;

    } > RAM


    /* Uninitialized data */

    .bss (NOLOAD) :
    {
        . = ALIGN(4);

        _sbss = .;

        *(.bss)
        *(.bss.*)

        *(.sbss)
        *(.sbss.*)

        *(COMMON)

        . = ALIGN(4);

        _ebss = .;

    } > RAM


    /* Stack */

    _stack_top = ORIGIN(RAM) + LENGTH(RAM);


    /* Memory boundary checks */

    ASSERT(SIZEOF(.text) <= LENGTH(IMEM),
           "Instruction memory overflow!")

    ASSERT(_ebss <= _stack_top,
           "Data memory overflow!")
}
