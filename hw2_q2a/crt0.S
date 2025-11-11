    .section .text.entry
    .globl _start
_start:
    /* 設定堆疊指標 */
    la   sp, _stack_top

    /* 清 .bss */
    la   a0, __bss_start
    la   a1, __bss_end
1:
    bge  a0, a1, 2f
    sw   zero, 0(a0)
    addi a0, a0, 4
    j    1b
2:
    /* 呼叫 C 的 main() */
    call main

    /* 若 main 返回，呼叫 exit(0) */
    li   a0, 0
    li   a7, 93        /* exit */
    ecall

    .section .bss
    .globl __bss_start, __bss_end
__bss_start:
    .word 0
__bss_end:
