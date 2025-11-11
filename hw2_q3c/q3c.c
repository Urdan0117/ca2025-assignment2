// q3c.c — RV32I only, no libc, no FPU/M, no 64-bit C ops

typedef unsigned int  u32;
typedef unsigned char u8;

// -------------------- syscalls (rv32emu) --------------------
static inline long sys_write(int fd, const void *buf, unsigned len){
    register long a0 asm("a0") = fd;
    register long a1 asm("a1") = (long)buf;
    register long a2 asm("a2") = len;
    register long a7 asm("a7") = 64; // write
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a7) : "memory");
    return a0;
}
static inline void sys_exit(int code){
    register long a0 asm("a0") = code;
    register long a7 asm("a7") = 93; // exit
    asm volatile("ecall" : "+r"(a0) : "r"(a7) : "memory");
    __builtin_unreachable();
}

// -------------------- tiny I/O --------------------
static const char HEXTAB[16] = "0123456789abcdef";

static void puts_cstr(const char *s){
    const char *p = s;
    while (*p) ++p;
    sys_write(1, s, (u32)(p - s));
}
static void put_hex32(u32 x){
    char buf[11];
    buf[0] = '0'; buf[1] = 'x';
    for(int i=0;i<8;i++){
        int sh = (7-i)*4;
        buf[2+i] = HEXTAB[(x >> sh) & 0xF];
    }
    buf[10] = '\n';
    sys_write(1, buf, 11);
}

// -------------------- rdcycle64 / sub64 --------------------
static inline u32 rdcycle(void){
    u32 x; asm volatile ("csrr %0, cycle" : "=r"(x)); return x;
}
static inline u32 rdcycleh(void){
    u32 x; asm volatile ("csrr %0, cycleh" : "=r"(x)); return x;
}
static inline void rdcycle64(u32 *hi, u32 *lo){
    u32 h0, l, h1;
    do {
        asm volatile ("" ::: "memory");   // 讀前柵欄
        h0 = rdcycleh();
        l  = rdcycle();
        h1 = rdcycleh();
        asm volatile ("" ::: "memory");   // 讀後柵欄
    } while (h0 != h1);
    *hi = h0; *lo = l;
}

static inline void sub64(u32 ah, u32 al, u32 bh, u32 bl, u32 *rh, u32 *rl){
    u32 lo = al - bl;
    u32 br = (al < bl);
    u32 hi = ah - bh - br;
    *rh = hi; *rl = lo;
}

#define BARRIER() asm volatile ("" ::: "memory")

// -------------------- helpers: clz / mul / (hi:lo)>>k --------------------
static u32 clz32(u32 x){
    if(!x) return 32;
    u32 n = 0;
    if(!(x & 0xFFFF0000u)){ n+=16; x<<=16; }
    if(!(x & 0xFF000000u)){ n+=8;  x<<=8;  }
    if(!(x & 0xF0000000u)){ n+=4;  x<<=4;  }
    if(!(x & 0xC0000000u)){ n+=2;  x<<=2;  }
    if(!(x & 0x80000000u)){ n+=1; }
    return n;
}

// 32x32 -> 64 soft-mul (shift-add)
static void mul32_u64(u32 a, u32 b, u32 *hi, u32 *lo){
    u32 H=0, L=0;
    for(int i=0;i<32;i++){
        if (b & 1u){
            u32 oldL = L;
            L += a;
            H += (L < oldL);   // carry
        }
        a <<= 1;
        b >>= 1;
    }
    *hi = H; *lo = L;
}

// (hi:lo) >> k (0..31) -> low 32
static u32 shr_u64_imm(u32 hi, u32 lo, u32 k){
    if(k==0) return lo;
    return (hi << (32-k)) | (lo >> k);
}

// (a*b) >> K
static u32 mul32_shrK(u32 a, u32 b, u32 K){
    u32 hi, lo; mul32_u64(a,b,&hi,&lo); return shr_u64_imm(hi,lo,K);
}
// (a*b + (1<<(K-1))) >> K  : rounded
static u32 mul32_shrK_rnd(u32 a, u32 b, u32 K){
    u32 hi, lo; mul32_u64(a,b,&hi,&lo);
    if(K){
        u32 r = 1u << (K-1);
        u32 old = lo; lo += r;
        if (lo < old) hi += 1; // carry
        return shr_u64_imm(hi,lo,K);
    }else{
        return lo; // no shift
    }
}

// -------------------- rsqrt LUT (Q16) --------------------
static const unsigned short rsqrt_table[32] = {
    65535,46341,32768,23170,16384,11585,8192,5793,
    4096,2896,2048,1448,1024,724,512,362,
    256,181,128,90,64,45,32,23,
    16,11,8,6,4,3,2,1
};

// -------------------- fast_rsqrt_u16(x) --------------------
// 輸入 x (u32)；輸出 ≈ 65536/sqrt(x)  (Q16)
__attribute__((noinline))
__attribute__((noinline, noipa))
u32 fast_rsqrt_u16(u32 x){
    if(x==0u) return 0u;           // 定義在 0：回傳 0
    if(x==1u) return 65536u;       // 精確 2^16

    // exp = 31 - clz(x)
    u32 exp = 31u - clz32(x);

    // y_base / y_next（exp==31 時跳過內插）
    u32 y_base, y_next;
    if(exp==31u){
        y_base = rsqrt_table[31];  // 1
        y_next = y_base;           // 避免往 0 內插
    }else{
        y_base = rsqrt_table[exp];
        y_next = rsqrt_table[exp+1];
    }

    // frac = (((x - 2^exp) << 16) >> exp)  —— 不用 64-bit C，拆 hi/lo
    u32 two_e = (exp==31)? 0x80000000u : (1u<<exp);
    u32 dif   = x - two_e;
    u32 hi    = (dif >> 16);
    u32 lo    = (dif << 16);
    u32 frac  = shr_u64_imm(hi, lo, exp);  // 0..65535

    // 線性內插 + 四捨五入
    u32 delta = y_base - y_next;
    u32 corr  = mul32_shrK_rnd(delta, frac, 16);
    u32 y     = y_base - corr;
    if(y==0u) y=1u; // 保底

    // 兩次 Newton： y = (y * ((3<<16) - (x*y*y>>16))) >> 17
    for(int i=0;i<2;i++){
        u32 y2_16 = mul32_shrK(y, y, 16);
        u32 xy2   = mul32_shrK(x, y2_16, 0);     // x*y^2（未除 2^16）
        if(xy2==0u) break;                       // 免 y 被 1.5x 上浮
        u32 t     = (3u<<16) - xy2;
        y = mul32_shrK_rnd(y, t, 17);
        if(y==0u) y=1u;
    }
    if (y==0u) y=1u;
    return y;
}

// -------------------- main --------------------
int main(void){
    static const char banner[] = "Quiz3C fast_rsqrt demo (2^16 scaling):\n";
    static const char cymsg[]  = "cycles (hi/lo):\n";
    puts_cstr(banner);

    // x=1, 16, 20（功能驗證）
    put_hex32(fast_rsqrt_u16(1));
    put_hex32(fast_rsqrt_u16(16));
    put_hex32(fast_rsqrt_u16(20));

    u32 sH,sL,eH,eL,dH,dL, y;
    volatile u32 x_meas = 20u;  // 讓輸入變成執行期讀取

    BARRIER(); rdcycle64(&sH,&sL); BARRIER();

    /* 兩種作法擇一即可 — 建議用(1)：
    * (1) 經由 volatile 變數讀入：
    */
    y = fast_rsqrt_u16(x_meas);

    /* (2) 或用 dummy asm 綁定輸入暫存器，防止最佳化/重排：
    u32 x = 20u;
    asm volatile ("" : "+r"(x) :: "memory");
    y = fast_rsqrt_u16(x);
    */

    BARRIER(); rdcycle64(&eH,&eL); BARRIER();
    sub64(eH,eL, sH,sL, &dH,&dL);


    // 再印一次 y（對齊你先前輸出），再印 cycles（hi/lo）
    put_hex32(y);
    puts_cstr(cymsg);
    put_hex32(dH);
    put_hex32(dL);

    // x=UINT32_MAX（應為 0x00000001）
    put_hex32(fast_rsqrt_u16(0xFFFFFFFFu));

    sys_exit(0);
}
