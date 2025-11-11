ENTRY(_start)

MEMORY {
  RAM (rwx) : ORIGIN = 0x00001000, LENGTH = 0x08000000
}

PHDRS {
  text PT_LOAD FLAGS(5);  /* PF_R | PF_X */
  data PT_LOAD FLAGS(6);  /* PF_R | PF_W */
}

SECTIONS {
  .text : {
    KEEP(*(.text.entry))
    *(.text*)
    *(.rodata*)
  } > RAM :text

  .data : { *(.data*) } > RAM :data

  .bss (NOLOAD) : {
    *(.bss*)
    *(COMMON)
  } > RAM :data

  . = ALIGN(16);
  PROVIDE(_stack_top = ORIGIN(RAM) + LENGTH(RAM));
}
