// mini_syscall.h
#pragma once
#include <stdint.h>
#include <stddef.h>

static inline long sys_write(int fd, const void* buf, size_t len) {
    register long a0 asm("a0") = fd;
    register const void* a1 asm("a1") = buf;
    register size_t a2 asm("a2") = len;
    register long a7 asm("a7") = 64; // write
    asm volatile ("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a7) : "memory");
    return a0;
}
static inline void sys_exit(int code) {
    register long a0 asm("a0") = code;
    register long a7 asm("a7") = 93; // exit
    asm volatile ("ecall" : : "r"(a0), "r"(a7) : "memory");
    __builtin_unreachable();
}
void puts_cstr(const char* s);