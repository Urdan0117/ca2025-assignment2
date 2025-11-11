    .text
    .globl  main
    .globl  fast_rsqrt_u16       # y = 2^16 / sqrt(x), x,y are uint32

# ----------------------
# Tiny I/O (rv32emu Linux-like syscalls)
# ----------------------

# a0 = const char* (C-string, no newline)
puts_cstr:
    addi  sp, sp, -16
    sw    ra, 12(sp)

    mv    a1, a0                # a1 = buf
    add   t0, x0, a1            # t0 = p
1:  lbu   t1, 0(t0)
    beqz  t1, 2f
    addi  t0, t0, 1
    j     1b
2:  sub   a2, t0, a1            # a2 = len
    li    a0, 1                 # fd = 1 (stdout)
    li    a7, 64                # SYS_write
    ecall

    lw    ra, 12(sp)
    addi  sp, sp, 16
    ret

# a0=u32 -> print "0xXXXXXXXX\n"
put_hex32:
    addi  sp, sp, -32
    sw    ra, 28(sp)

    la    t0, _hex              # hex table
    li    t1, 8                 # nibble counter
    li    t2, '0'
    sb    t2, 0(sp)
    li    t2, 'x'
    sb    t2, 1(sp)

    mv    t3, a0                # value
    li    a3, 9                 # rightmost hex position index (2..9)

ph_lp:
    addi  t1, t1, -1            # t1: 7..0
    slli  t4, t1, 2             # shift = t1*4
    srl   t5, t3, t4
    andi  t5, t5, 0xF
    add   t5, t5, t0
    lbu   t6, 0(t5)

    sub   a2, a3, t1            # pos = 9 - t1
    add   a2, sp, a2
    sb    t6, 0(a2)

    bnez  t1, ph_lp

    li    t6, 10
    sb    t6, 10(sp)

    li    a0, 1
    addi  a1, sp, 0
    li    a2, 11
    li    a7, 64                # write
    ecall

    lw    ra, 28(sp)
    addi  sp, sp, 32
    ret

_hex:
    .ascii "0123456789abcdef"

# ----------------------
# 32x32 -> 64 multiply via shift-add (no M)
# in: a0=a, a1=b ; out: a0=hi, a1=lo
# ----------------------
mul32_u64:
    addi  sp, sp, -16
    sw    ra, 12(sp)
    li    t0, 0                 # hi
    li    t1, 0                 # lo
    mv    t2, a0                # multiplicand
    mv    t3, a1                # multiplier
    li    t4, 32
1:
    andi  t5, t3, 1
    beqz  t5, 2f
    add   t1, t1, t2
    sltu  t5, t1, t2            # carry
    add   t0, t0, t5
2:
    slli  t2, t2, 1
    srli  t3, t3, 1
    addi  t4, t4, -1
    bnez  t4, 1b

    mv    a0, t0
    mv    a1, t1
    lw    ra, 12(sp)
    addi  sp, sp, 16
    ret

# (hi:lo) >> imm (0..31) -> return low32 in a0
# in: a0=hi, a1=lo, a2=K
shr_u64_imm:
    beqz  a2, 1f               # K==0 -> return lo
    li    t0, 32
    sub   t1, t0, a2
    sll   t2, a0, t1
    srl   t3, a1, a2
    or    a0, t2, t3
    ret
1:
    mv    a0, a1
    ret

# (a*b) >> K ; in: a0=a, a1=b, a2=K ; out: a0=result
mul32_shrK:
    addi  sp, sp, -16
    sw    ra, 12(sp)
    sw    a2,  8(sp)           # save K

    mv    t0, a0
    mv    t1, a1
    jal   ra, mul32_u64        # a0=hi, a1=lo

    lw    a2,  8(sp)           # restore K
    jal   ra, shr_u64_imm      # a0 = (hi:lo)>>K

    lw    ra, 12(sp)
    addi  sp, sp, 16
    ret



# (a*b + (1<<(K-1))) >> K  : rounded right shift
# in: a0=a, a1=b, a2=K ; out: a0=result
mul32_shrK_rnd:
    addi  sp, sp, -20
    sw    ra, 16(sp)
    sw    a2, 12(sp)           # save K

    mv    t0, a0
    mv    t1, a1
    jal   ra, mul32_u64        # a0=hi, a1=lo (prod)

    lw    a2, 12(sp)           # K
    addi  t2, a2, -1
    li    t3, 1
    sll   t3, t3, t2           # t3 = 1<<(K-1)

    add   a1, a1, t3           # lo += round
    sltu  t4, a1, t3           # carry?
    add   a0, a0, t4           # hi += carry

    jal   ra, shr_u64_imm      # >>K

    lw    ra, 16(sp)
    addi  sp, sp, 20
    ret

# ---------------------------------------------------------
# mul_q16_rnd: (delta * frac + (1<<15)) >> 16
#   in : a0 = delta (0..65535), a1 = frac (0..65535)
#   out: a0 = result (0..65535)
# 說明：只做 16 次位移加法，先加 round=1<<15 以達四捨五入；
#       不呼叫其他函式，無需保存 ra，僅用 t0,t2,t5 暫存器。
# ---------------------------------------------------------
mul_q16_rnd:
    li    t0, 1
    slli  t0, t0, 15        # t0 = acc = 1<<15 (round)
    li    t2, 16            # 16 steps
1:
    andi  t5, a1, 1
    beqz  t5, 2f
    add   t0, t0, a0        # acc += a
2:
    slli  a0, a0, 1         # a <<= 1
    srli  a1, a1, 1         # b >>= 1
    addi  t2, t2, -1
    bnez  t2, 1b
    srli  a0, t0, 16        # return acc >> 16
    ret


# ----------------------
# clz32 (binary search)
# in: a0=x  out: a0=clz
# ----------------------
clz32:
    beqz  a0, .clz_zero
    li    t0, 0
    srli  t1, a0, 16
    bnez  t1, 1f
    addi  t0, t0, 16
    slli  a0, a0, 16
1:
    srli  t1, a0, 24
    bnez  t1, 2f
    addi  t0, t0, 8
    slli  a0, a0, 8
2:
    srli  t1, a0, 28
    bnez  t1, 3f
    addi  t0, t0, 4
    slli  a0, a0, 4
3:
    srli  t1, a0, 30
    bnez  t1, 4f
    addi  t0, t0, 2
    slli  a0, a0, 2
4:
    srli  t1, a0, 31
    bnez  t1, 5f
    addi  t0, t0, 1
5:
    mv    a0, t0
    ret
.clz_zero:
    li    a0, 32
    ret

# 讀 64-bit cycle：用 cycleh-cycle-cycleh 三段式避免跨越
# out: a0 = hi, a1 = lo
rdcycle64:
1:  csrr  a0, cycleh
    csrr  a1, cycle
    csrr  t0, cycleh
    bne   a0, t0, 1b
    ret

# 正確的 64-bit 減法
# (a0:a1) - (a2:a3) → out a0=hi, a1=lo
sub_u64:
    sltu  t0, a1, a3        # 先比較：若低位 end_lo < start_lo，會借位
    sub   a1, a1, a3        # 做低位相減
    sub   a0, a0, a2        # 做高位相減
    sub   a0, a0, t0        # 扣掉借位
    ret


# ----------------------
# fast_rsqrt_u16:
#   Input : a0 = x (uint32)
#   Output: a0 = y ≈ 65536 / sqrt(x)  (Q16)
#   Method: 32-entry LUT + linear interpolation + 2× Newton (rounded)
# ----------------------
fast_rsqrt_u16:
    addi  sp, sp, -32
    sw    ra, 28(sp)
    sw    s0, 24(sp)
    sw    s1, 20(sp)
    sw    s2, 16(sp)
    sw    s3, 12(sp)

    mv    s0, a0                 # s0 = x
    beqz  s0, .rsqrt_ret0        # x==0 -> 0
    li    t5, 1                  # <<< 補丁 A：x==1 精確回傳
    beq   s0, t5, .rsqrt_one

    # exp = 31 - clz(x)
    mv    a0, s0
    jal   ra, clz32
    li    t0, 31
    sub   s1, t0, a0             # s1 = exp

    # exp==31 時直接使用 table[31]
    la    t1, rsqrt_table
    slli  t2, s1, 1
    add   t3, t1, t2
    lhu   s2, 0(t3)              # y_base
    li    t4, 31
    beq   s1, t4, 1f
    addi  t3, t3, 2
    lhu   s3, 0(t3)              # y_next
    j     2f

    1:  
        mv    s3, s2              # exp==31: y_next=y_base, delta=0
    2:  
        sub   t5, s2, s3          # delta = y_base - y_next


    # frac = (((x - (1<<exp)) << 16) >> exp)   ; 64-bit safe shifts
    li    t6, 1
    sll   t6, t6, s1             # (1U<<exp)
    sub   t6, s0, t6             # (x - 2^exp)
    srli  t0, t6, 16             # hi
    slli  t1, t6, 16             # lo
    mv    a0, t0
    mv    a1, t1
    mv    a2, s1
    jal   ra, shr_u64_imm        # a0 = frac
    mv    t2, a0                 # t2 = frac (0..65535)

    # y = y_base - ((delta * frac + 1<<15) >> 16)  ; Q16 專用乘 + 四捨五入
    mv    a0, t5                # a0 = delta (0..65535)
    mv    a1, t2                # a1 = frac  (0..65535)
    jal   ra, mul_q16_rnd
    sub   s2, s2, a0            # s2 = y_base - corr


    # >>> PATCH 2: 內插後 y 不得為 0，保底為 1 <<<
    beqz  s2, 1f
    j     2f
1:  li    s2, 1
2:


    # Newton (2 iterations, rounded): y = (y * ((3<<16) - (x*y*y>>16))) >> 17
    li    t6, 2
.nr_loop:
    # y2_16 = (y*y) >> 16
    mv    a0, s2
    mv    a1, s2
    li    a2, 16
    jal   ra, mul32_shrK
    mv    t0, a0                 # t0 = y2_16

    # xy2 = x * y2_16
    mv    a0, s0
    mv    a1, t0
    li    a2, 0
    jal   ra, mul32_shrK
    mv    t1, a0                 # t1 = xy2

    beqz  t1, .nr_done           # <<< 新增：避免 y 被 1.5x 上浮的保護 >>>


    # y = (y * ((3<<16) - xy2)) >> 17   (rounded)
    li    t2, 3
    slli  t2, t2, 16             # t2 = 0x00030000
    sub   t2, t2, t1             # t2 = (3<<16) - xy2
    mv    a0, s2
    mv    a1, t2
    li    a2, 17
    jal   ra, mul32_shrK_rnd     # rounded shift
    mv    s2, a0

    # >>> PATCH 3: Newton 更新後再保底一次 <<<
    beqz  s2, 3f
    j     4f
3:  li    s2, 1
4:

    addi  t6, t6, -1
    bnez  t6, .nr_loop

.nr_done:

    mv    a0, s2                 # a0 = y
    beqz  a0, .rsqrt_set_min1    # <<< 補丁 C：正數輸入不允許 0 輸出
    j     .rsqrt_ep

.rsqrt_set_min1:
    li    a0, 1
    j     .rsqrt_ep

.rsqrt_one:
    lui   a0, 0x10               # 修正: 0x00010000 (65536)
    j     .rsqrt_ep


.rsqrt_ret0:
    li    a0, 0

.rsqrt_ep:
    lw    s3, 12(sp)
    lw    s2, 16(sp)
    lw    s1, 20(sp)
    lw    s0, 24(sp)
    lw    ra, 28(sp)
    addi  sp, sp, 32
    ret

# ----------------------
# Test main
# ----------------------
main:
    la   a0, banner
    jal  ra, puts_cstr

    # x=1 -> y=65536 (0x00010000)
    li   a0, 1
    jal  ra, fast_rsqrt_u16
    jal  ra, put_hex32

    # x=16 -> y=16384 (0x00004000)
    li   a0, 16
    jal  ra, fast_rsqrt_u16
    jal  ra, put_hex32

    # x=20 -> around 0x0000394x (≈14653..14669)
    li   a0, 20
    jal  ra, fast_rsqrt_u16
    jal  ra, put_hex32



    # 量測 fast_rsqrt_u16(x=20) 執行時間
    jal   ra, rdcycle64      # start
    mv    s0, a0
    mv    s1, a1

    li    a0, 20
    jal   ra, fast_rsqrt_u16

    jal   ra, rdcycle64      # end
    mv    a2, s0
    mv    a3, s1
    jal   ra, sub_u64        # (end - start)


    li   a0, 20
    jal  ra, fast_rsqrt_u16
    mv   s2, a0                 # 保存 y (之後要印)

    jal  ra, rdcycle64          # end
    mv   a2, s0                 # start_hi
    mv   a3, s1                 # start_lo
    jal  ra, sub_u64            # a0=diff_hi, a1=diff_lo

    mv   s3, a0                 # 保存 diff_hi
    mv   s4, a1                 # 保存 diff_lo

    # 先印計算結果 y（第二個 0x00003940 屬於這行）
    mv   a0, s2
    jal  ra, put_hex32

    # 再印 cycles（hi/lo）
    la   a0, msg_cycles
    jal  ra, puts_cstr
    mv   a0, s3                 # diff_hi
    jal  ra, put_hex32
    mv   a0, s4                 # diff_lo
    jal  ra, put_hex32
    # --- end measure ---


    # x=UINT32_MAX -> 1
    li   a0, -1
    jal  ra, fast_rsqrt_u16
    jal  ra, put_hex32

    li   a0, 0
    li   a7, 93                 # exit(0)
    ecall

    .data
msg_cycles:
    .asciz "cycles (hi/lo):\n"
banner:
    .asciz "Quiz3C fast_rsqrt demo (2^16 scaling):\n"

# 32-entry rsqrt LUT (Q16). First entry uses 65535 (fits in 16-bit).
    .section .rodata
    .balign 2
rsqrt_table:
    .hword 65535
    .hword 46341
    .hword 32768
    .hword 23170 
    .hword 16384
    .hword 11585
    .hword 8192
    .hword 5793
    .hword 4096
    .hword 2896
    .hword 2048
    .hword 1448
    .hword 1024
    .hword 724
    .hword 512
    .hword 362
    .hword 256
    .hword 181
    .hword 128
    .hword 90
    .hword 64
    .hword 45
    .hword 32
    .hword 23
    .hword 16
    .hword 11
    .hword 8
    .hword 6
    .hword 4
    .hword 3
    .hword 2
    .hword 1
