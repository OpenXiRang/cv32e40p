OUTPUT_ARCH("riscv")
ENTRY(_start)
SECTIONS {
  . = 0x00000000;
  .text.boot : { *(.text.boot) }
  . = 0x00000080;
  .text.init : { *(.text.init) }
  .text : { *(.text*) }
  .rodata : { *(.rodata*) }
  .data : { *(.data*) }
  .bss : { __bss_start = .; *(.bss*) *(COMMON) __bss_end = .; }
  . = ALIGN(16);
  __freertos_irq_stack_top = . + 0x1000;
  _stack_top = __freertos_irq_stack_top;
}
