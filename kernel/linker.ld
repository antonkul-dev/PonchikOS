/* Output format: 64-bit ELF for x86_64 */
OUTPUT_FORMAT(elf64-x86-64)

/* Kernel entry point */
ENTRY(kernel_main)

/* Define memory segments and their permissions */
PHDRS
{
    limine_requests PT_LOAD FLAGS(0x06);
    text            PT_LOAD FLAGS(0x05);
    rodata          PT_LOAD FLAGS(0x04);
    data            PT_LOAD FLAGS(0x06);
}

SECTIONS
{
    /* Higher-half kernel address */
    . = 0xffffffff80000000;

    /* Limine requests */
    .limine_requests :
    {
        KEEP(*(.limine_requests_start))
        KEEP(*(.limine_requests))
        KEEP(*(.limine_requests_end))
    } :limine_requests

    /* Kernel code */
    . = ALIGN(CONSTANT(MAXPAGESIZE));

    .text :
    {
        *(.text .text.*)
    } :text

    /* Read-only data */
    . = ALIGN(CONSTANT(MAXPAGESIZE));

    .rodata :
    {
        *(.rodata .rodata.*)
    } :rodata

    /* Build ID */
    .note.gnu.build-id :
    {
        *(.note.gnu.build-id)
    } :rodata

    /* Initialized data */
    . = ALIGN(CONSTANT(MAXPAGESIZE));

    .got :
    {
        *(.got)
    } :data

    .got.plt :
    {
        *(.got.plt)
    } :data

    .data :
    {
        *(.data .data.*)
    } :data

    /* Uninitialized data */
    .bss :
    {
        *(.bss .bss.*)
        *(COMMON)
    } :data

    /* Discard unnecessary sections */
    /DISCARD/ :
    {
        *(.eh_frame*)
        *(.note .note.*)
    }
}