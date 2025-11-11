// mini_syscall.c
#include "mini_syscall.h"
void puts_cstr(const char* s){
    const char* p = s;
    while (*p) p++;
    sys_write(1, s, (size_t)(p - s));
    sys_write(1, "\n", 1);
}
