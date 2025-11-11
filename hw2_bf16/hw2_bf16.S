############################################################
# File   : bf16_all_fixed.S
# Target : RISC-V RV32I (Ripes-compatible)
# Notes  : 修正 bgt/ble 類助記詞、立即數溢位、label 對齊、16-bit 遮罩
#          ★ 本版加入所有必要的 s* 保存/還原 (callee-saved)
############################################################

.data                                         # 資料區

msg_suite_ok:     .asciz "BF16 suite: PASS\n"
msg_suite_fail:   .asciz "BF16 suite: FAIL\n"

msg_t1:           .asciz "[OK ] f32_to_bf16\n"
msg_t1f:          .asciz "[FAIL] f32_to_bf16\n"

msg_t2:           .asciz "[OK ] bf16_to_f32\n"
msg_t2f:          .asciz "[FAIL] bf16_to_f32\n"

msg_add:          .asciz "[OK ] add_bf16\n"
msg_addf:         .asciz "[FAIL] add_bf16\n"

msg_sub:          .asciz "[OK ] sub_bf16\n"
msg_subf:         .asciz "[FAIL] sub_bf16\n"

msg_mul:          .asciz "[OK ] mul_bf16\n"
msg_mulf:         .asciz "[FAIL] mul_bf16\n"

msg_div:          .asciz "[OK ] div_bf16\n"
msg_divf:         .asciz "[FAIL] div_bf16\n"

msg_sqrt:         .asciz "[OK ] sqrt_bf16\n"
msg_sqrtf:        .asciz "[FAIL] sqrt_bf16\n"


.text                                        # 程式區
    .globl  main
    .globl  f32_to_bf16
    .globl  bf16_to_f32
    .globl  add_bf16
    .globl  sub_bf16
    .globl  mul_bf16
    .globl  div_bf16
    .globl  sqrt_bf16
    .globl  mul_u16
    .globl  puts_cstr

# a0 = const char* cstr
puts_cstr:
    addi  sp, sp, -16
    sw    ra, 12(sp)

    add   t0, x0, a0          # t0 = p (掃長度)
1:  lbu   t1, 0(t0)
    beqz  t1, 2f
    addi  t0, t0, 1
    j     1b
2:
    sub   a2, t0, a0          # a2 = len
    add   a1, x0, a0          # a1 = buf
    li    a0, 1               # a0 = fd=1 (stdout)
    li    a7, 64              # SYS_write
    ecall

    lw    ra, 12(sp)
    addi  sp, sp, 16
    ret

#============================================================
# main：呼叫各函式做基本測試並列印 PASS/FAIL
#============================================================
main:
    addi  sp, sp, -16                       # 建立簡易 stack frame
    sw    ra, 12(sp)                        # 保存返回位址
    li    s0, 1                             # s0 = suite_pass = 1

#------------------ T1: f32_to_bf16 ------------------
    li    a0, 0x3F800000                    # 1.0f
    jal   ra, f32_to_bf16                   # -> 0x3F80 (bf16)
    li    t0, 0x3F80
    bne   a0, t0, print_t1_fail
print_t1_ok:
    la    a0, msg_t1
    jal   ra, puts_cstr
    j     t1_done
print_t1_fail:
    la    a0, msg_t1f
    jal   ra, puts_cstr
    li    s0, 0

#------------------ T2: bf16_to_f32 ------------------
t1_done:
    li    a0, 0x4000                        # bf16(2.0) -> f32 0x40000000
    jal   ra, bf16_to_f32
    li    t0, 0x40000000
    bne   a0, t0, print_t2_fail
print_t2_ok:
    la    a0, msg_t2
    jal   ra, puts_cstr
    j     t2_done
print_t2_fail:
    la    a0, msg_t2f
    jal   ra, puts_cstr
    li    s0, 0

#------------------ ADD: 1.0 + 1.0 = 2.0 ------------
t2_done:
    li    a0, 0x3F80                        # 1.0
    li    a1, 0x3F80                        # 1.0
    jal   ra, add_bf16                      # -> 2.0 (0x4000)
    li    t0, 0x4000
    bne   a0, t0, print_add_fail
print_add_ok:
    la    a0, msg_add
    jal   ra, puts_cstr
    j     add_done
print_add_fail:
    la    a0, msg_addf
    jal   ra, puts_cstr
    li    s0, 0

#------------------ SUB: 2.0 - 1.0 = 1.0 ------------
add_done:
    li    a0, 0x4000                        # 2.0
    li    a1, 0x3F80                        # 1.0
    jal   ra, sub_bf16                      # -> 1.0 (0x3F80)
    li    t0, 0x3F80
    bne   a0, t0, print_sub_fail
print_sub_ok:
    la    a0, msg_sub
    jal   ra, puts_cstr
    j     sub_done
print_sub_fail:
    la    a0, msg_subf
    jal   ra, puts_cstr
    li    s0, 0

#------------------ MUL: 1.5 * 2.0 = 3.0 ------------
sub_done:
    li    a0, 0x3FC0                        # 1.5
    li    a1, 0x4000                        # 2.0
    jal   ra, mul_bf16                      # -> 3.0 (0x4040)
    li    t0, 0x4040
    bne   a0, t0, print_mul_fail
print_mul_ok:
    la    a0, msg_mul
    jal   ra, puts_cstr
    j     mul_done
print_mul_fail:
    la    a0, msg_mulf
    jal   ra, puts_cstr
    li    s0, 0

#------------------ DIV: 3.0 / 2.0 = 1.5 ------------
mul_done:
    li    a0, 0x4040                        # 3.0
    li    a1, 0x4000                        # 2.0
    jal   ra, div_bf16                      # -> 1.5 (0x3FC0)
    li    t0, 0x3FC0
    bne   a0, t0, print_div_fail
print_div_ok:
    la    a0, msg_div
    jal   ra, puts_cstr
    j     div_done
print_div_fail:
    la    a0, msg_divf
    jal   ra, puts_cstr
    li    s0, 0

#------------------ SQRT: sqrt(4.0) = 2.0 -----------
div_done:
    li    a0, 0x4080                        # 4.0
    jal   ra, sqrt_bf16                     # -> 2.0 (0x4000)
    li    t0, 0x4000
    bne   a0, t0, print_sqrt_fail
print_sqrt_ok:
    la    a0, msg_sqrt
    jal   ra, puts_cstr
    j     sqrt_done
print_sqrt_fail:
    la    a0, msg_sqrtf
    jal   ra, puts_cstr
    li    s0, 0

#------------------ 總結 SUITE 結果 ------------------
sqrt_done:
    bnez  s0, suite_ok
suite_fail:
    la    a0, msg_suite_fail
    jal   ra, puts_cstr
    j     exit_suite
suite_ok:
    la    a0, msg_suite_ok
    jal   ra, puts_cstr
exit_suite:
    lw    ra, 12(sp)                        # ★ 對稱恢復 ra/sp（雖 ecall 10 不返回）
    addi  sp, sp, 16
    li    a0, 0                             # exit code
    li    a7, 93                            # SYS_exit
    ecall

#============================================================
# f32_to_bf16  (leaf; 不使用 s*；不需保存)
#============================================================
f32_to_bf16:
    srli  t0, a0, 23
    andi  t0, t0, 0xFF
    li    t1, 0xFF
    beq   t0, t1, f32_is_special            # exp==0xFF -> Inf/NaN
    srli  t2, a0, 16
    andi  t2, t2, 1
    li    t3, 0x7FFF                        # 0.5 ULP
    add   t2, t2, t3
    add   a0, a0, t2
    srli  a0, a0, 16
    ret
f32_is_special:
    srli  a0, a0, 16
    ret

#============================================================
# bf16_to_f32  (leaf; 不使用 s*；不需保存)
#============================================================
bf16_to_f32:
    slli  a0, a0, 16
    ret

#============================================================
# add_bf16 (V2, leaf)
# 參數：a0 = A(bf16 low16), a1 = B(bf16 low16)
# 回傳：a0 = (A+B) 的 bf16（上 16 = 0）
# 特點：
#   - 不使用 s*，不用建堆疊（leaf）
#   - 相減路徑用分段移位，避免 while 迴圈
#============================================================
add_bf16:
    # ---- 取乾淨 16 位 ----
    slli  a2, a0, 16              # a2 = A (低16位)
    srli  a2, a2, 16
    slli  a3, a1, 16              # a3 = B (低16位)
    srli  a3, a3, 16

    # ---- 拆欄位 ----
    srli  t0, a2, 15              # sign_a
    andi  t0, t0, 1
    srli  t1, a3, 15              # sign_b
    andi  t1, t1, 1
    srli  t2, a2, 7               # exp_a
    andi  t2, t2, 0xFF
    srli  t3, a3, 7               # exp_b
    andi  t3, t3, 0xFF
    andi  a4, a2, 0x7F            # mant_a
    andi  a5, a3, 0x7F            # mant_b

    # ---- 特殊值 ----
    li    t6, 0xFF
    beq   t2, t6, add_a_special_leaf
    beq   t3, t6, add_b_special_leaf

    # ---- 零值快速路徑 ----
    beq   t2, x0, add_chk_a_zero_leaf
    j     add_chk_b_zero_leaf
add_chk_a_zero_leaf:
    beq   a4, x0, add_ret_b_leaf          # A==0 → B
add_chk_b_zero_leaf:
    beq   t3, x0, add_chk_b_is_zero_leaf
    j     add_norm_leaf
add_chk_b_is_zero_leaf:
    beq   a5, x0, add_ret_a_leaf          # B==0 → A

# ---- 規範化（補隱含 1）----
add_norm_leaf:
    bnez  t2, add_a_set1_leaf
    j     add_b_set1_leaf
add_a_set1_leaf:
    ori   a4, a4, 0x80                    # A 規範：補 1
add_b_set1_leaf:
    beqz  t3, add_align_leaf              # exp_b==0 不補
    ori   a5, a5, 0x80
    j     add_align_leaf

# ---- 指數對齊 ----
add_align_leaf:
    sub   t4, t2, t3                      # exp_diff
    blt   x0, t4, add_a_bigger_leaf       # >0 → A 大
    blt   t4, x0, add_b_bigger_leaf       # <0 → B 大
    add   a6, x0, t2                      # 相等
    j     add_op_leaf
add_a_bigger_leaf:
    add   a6, x0, t2
    li    t6, 8
    blt   t6, t4, add_ret_a_leaf          # 差 > 8 → 回 A
    srl   a5, a5, t4
    j     add_op_leaf
add_b_bigger_leaf:
    add   a6, x0, t3
    li    t6, -8
    blt   t4, t6, add_ret_b_leaf          # 差 < -8 → 回 B
    sub   t6, x0, t4
    srl   a4, a4, t6

# ---- 加/減 ----
add_op_leaf:
    beq   t0, t1, add_same_sign_leaf      # 同號 → 加
    # 不同號 → 大減小
    bge   a4, a5, add_a_ge_b_leaf
    add   a7, x0, t1                      # result_sign = sign_b
    sub   t5, a5, a4                      # mant = B - A
    j     add_norm_diff_leaf
add_a_ge_b_leaf:
    add   a7, x0, t0                      # result_sign = sign_a
    sub   t5, a4, a5                      # mant = A - B

# ---- 相減後規範化（分段移位，一次到位）----
add_norm_diff_leaf:
    beq   t5, x0, add_ret_zero_leaf
    andi  t6, t5, 0x40
    bnez  t6, add_shift_1
    andi  t6, t5, 0x20
    bnez  t6, add_shift_2
    andi  t6, t5, 0x10
    bnez  t6, add_shift_3
    andi  t6, t5, 0x08
    bnez  t6, add_shift_4
    andi  t6, t5, 0x04
    bnez  t6, add_shift_5
    andi  t6, t5, 0x02
    bnez  t6, add_shift_6
    slli  t5, t5, 7
    addi  a6, a6, -7
    j     add_post_norm
add_shift_1:
    slli  t5, t5, 1
    addi  a6, a6, -1
    j     add_post_norm
add_shift_2:
    slli  t5, t5, 2
    addi  a6, a6, -2
    j     add_post_norm
add_shift_3:
    slli  t5, t5, 3
    addi  a6, a6, -3
    j     add_post_norm
add_shift_4:
    slli  t5, t5, 4
    addi  a6, a6, -4
    j     add_post_norm
add_shift_5:
    slli  t5, t5, 5
    addi  a6, a6, -5
    j     add_post_norm
add_shift_6:
    slli  t5, t5, 6
    addi  a6, a6, -6
add_post_norm:
    bge   x0, a6, add_ret_zero_leaf       # exp<=0 → 0
    j     add_pack_leaf

# ---- 同號相加 ----
add_same_sign_leaf:
    add   a7, x0, t0                      # result_sign
    add   t5, a4, a5                      # mant = A + B
    andi  t6, t5, 0x100
    beq   t6, x0, add_pack_leaf
    srli  t5, t5, 1
    addi  a6, a6, 1
    li    t6, 0xFF
    bge   a6, t6, add_to_inf_leaf

# ---- 打包 ----
add_pack_leaf:
    slli  a7, a7, 15
    andi  a6, a6, 0xFF
    slli  a6, a6, 7
    andi  t5, t5, 0x7F
    or    a0, a7, a6
    or    a0, a0, t5
    ret

add_to_inf_leaf:
    slli  a7, a7, 15
    li    t6, 0x7F80
    or    a0, a7, t6
    ret

# ---- 快速返回 ----
add_ret_zero_leaf:
    li    a0, 0x0000
    ret
add_ret_a_leaf:
    add   a0, x0, a2
    ret
add_ret_b_leaf:
    add   a0, x0, a3
    ret

# ---- 特殊值 ----
add_a_special_leaf:
    bnez  a4, add_ret_a_leaf              # NaN(A)
    beq   t3, t6, add_both_inf_nan_leaf   # A=Inf 且 B=Inf?
    add   a0, x0, a2                      # A=Inf, B 非特殊
    ret
add_both_inf_nan_leaf:
    bnez  a5, add_ret_b_leaf              # NaN(B)
    beq   t0, t1, add_ret_b_leaf          # 同號 Inf → 回 B
    li    a0, 0x7FC0                      # +Inf + (-Inf) = NaN
    ret

add_b_special_leaf:
    bnez  a5, add_ret_b_leaf              # NaN(B)
    add   a0, x0, a3                      # B=Inf
    ret

#============================================================
# sub_bf16   (A - B) = A + (-B)
# 只需保存 ra（caller-saved），本函式會呼叫 add_bf16
#============================================================
sub_bf16:
    addi  sp, sp, -4
    sw    ra, 0(sp)
    li    t6, 0x8000
    xor   a1, a1, t6                         # 反轉 B 的符號
    jal   ra, add_bf16
    lw    ra, 0(sp)
    addi  sp, sp, 4
    ret

#============================================================
# mul_bf16   (A * B) — 內聯 8x8 乘法 + RNE 捨入
# 使用 s1,s2,s3,s4,s8,s9,s10；不再呼叫 mul_u16
#============================================================
mul_bf16:
    addi  sp, sp, -28
    sw    s1,  0(sp)
    sw    s2,  4(sp)
    sw    s3,  8(sp)
    sw    s4, 12(sp)
    sw    s8, 16(sp)
    sw    s9, 20(sp)
    sw    s10,24(sp)

    slli  s8, a0, 16                        # A
    srli  s8, s8, 16
    slli  s9, a1, 16                        # B
    srli  s9, s9, 16

    srli  t0, s8, 15                        # sign_a
    andi  t0, t0, 1
    srli  t1, s9, 15                        # sign_b
    andi  t1, t1, 1
    xor   s1, t0, t1                        # result_sign
    srli  t2, s8, 7                         # exp_a
    andi  t2, t2, 0xFF
    srli  t3, s9, 7                         # exp_b
    andi  t3, t3, 0xFF
    andi  t4, s8, 0x7F                      # mant_a
    andi  t5, s9, 0x7F                      # mant_b

    li    t6, 0xFF
    beq   t2, t6, mul_a_special
    beq   t3, t6, mul_b_special
    beq   t2, x0, mul_chk_a_zero
    beq   t3, x0, mul_chk_b_zero
    j     mul_norm_go
mul_chk_a_zero:
    beqz  t4, mul_zero
    j     mul_norm_go
mul_chk_b_zero:
    beqz  t5, mul_zero

mul_norm_go:
    addi  s2, x0, 0
    bnez  t2, mul_a_ok
    beqz  t4, mul_zero
mul_a_den_loop:
    andi  t6, t4, 0x80
    bnez  t6, mul_a_normed
    slli  t4, t4, 1
    addi  s2, s2, -1
    j     mul_a_den_loop
mul_a_normed:
    addi  t2, x0, 1
    j     mul_b_chk
mul_a_ok:
    ori   t4, t4, 0x80

mul_b_chk:
    bnez  t3, mul_b_ok
    beqz  t5, mul_zero
mul_b_den_loop:
    andi  t6, t5, 0x80
    bnez  t6, mul_b_normed
    slli  t5, t5, 1
    addi  s2, s2, -1
    j     mul_b_den_loop
mul_b_normed:
    addi  t3, x0, 1
    j     mul_do
mul_b_ok:
    ori   t5, t5, 0x80

mul_do:
    # ---- 內聯 8x8 乘法：s3 = t4 * t5 ----
    li    s3, 0
    add   t6, x0, t5                        # multiplier
    add   s10, x0, t4                       # multiplicand
    li    t0, 8
mul8_loop:
    andi  t1, t6, 1
    beqz  t1, mul8_skip_add
    add   s3, s3, s10
mul8_skip_add:
    slli  s10, s10, 1
    srli  t6,  t6,  1
    addi  t0, t0, -1
    bnez  t0, mul8_loop

    # result_exp = exp_a + exp_b - 127 + exp_adjust
    add   s4, t2, t3
    addi  s4, s4, -127
    add   s4, s4, s2

    # 正規化 + RNE
    li    t6, 0x8000
    and   t6, s3, t6
    beqz  t6, mul_norm_lt2

# >= 2.0
mul_norm_ge2:
    addi  s4, s4, 1
    srli  s10, s3, 8                        # m8
    andi  t0,  s10, 0x7F                    # frac7
    srli  t1, s3, 7                         # guard
    andi  t1, t1, 1
    andi  t2, s3, 0x7F                      # sticky
    j     mul_round

# [1,2]
mul_norm_lt2:
    srli  s10, s3, 7                        # m8
    andi  t0,  s10, 0x7F                    # frac7
    srli  t1, s3, 6                         # guard
    andi  t1, t1, 1
    andi  t2, s3, 0x3F                      # sticky

mul_round:
    beqz  t1, mul_after_round               # guard=0 → 不進位
    bnez  t2, mul_do_round                  # sticky!=0 → 進位
    andi  t3, t0, 1                         # tie: LSB=1 才進位（最近偶數）
    beqz  t3, mul_after_round
mul_do_round:
    addi  t0, t0, 1
    li    t3, 0x80
    bne   t0, t3, mul_after_round
    li    t0, 0x00
    addi  s4, s4, 1

mul_after_round:
    li    t6, 0xFF
    bge   s4, t6, mul_to_inf
    bge   x0, s4, mul_underflow

    slli  s1, s1, 15
    andi  s4, s4, 0xFF
    slli  s4, s4, 7
    andi  t0, t0, 0x7F
    or    a0, s1, s4
    or    a0, a0, t0
    j     mul_epilogue

mul_to_inf:
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     mul_epilogue
mul_underflow:
    slli  a0, s1, 15
    j     mul_epilogue
mul_zero:
    slli  a0, s1, 15
    j     mul_epilogue
mul_a_special:
    bnez  t4, mul_ret_a
    beq   t3, x0, mul_inf_times_zero
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     mul_epilogue
mul_b_special:
    bnez  t5, mul_ret_b
    beq   t2, x0, mul_inf_times_zero
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     mul_epilogue
mul_inf_times_zero:
    li    a0, 0x7FC0
    j     mul_epilogue
mul_ret_a:
    add   a0, x0, s8
    j     mul_epilogue
mul_ret_b:
    add   a0, x0, s9
    j     mul_epilogue

mul_epilogue:

    lw    s10,24(sp)
    lw    s9, 20(sp)
    lw    s8, 16(sp)
    lw    s4, 12(sp)
    lw    s3,  8(sp)
    lw    s2,  4(sp)
    lw    s1,  0(sp)
    addi  sp, sp, 28
    ret

#============================================================
# div_bf16   (A / B)
# 使用 s1,s2,s3,s4,s5,s8,s9,s10
#============================================================
div_bf16:
    addi  sp, sp, -32
    sw    s1,  0(sp)
    sw    s2,  4(sp)
    sw    s3,  8(sp)
    sw    s4, 12(sp)
    sw    s5, 16(sp)
    sw    s8, 20(sp)
    sw    s9, 24(sp)
    sw    s10,28(sp)

    slli  s8, a0, 16                        # A
    srli  s8, s8, 16
    slli  s9, a1, 16                        # B
    srli  s9, s9, 16

    srli  t0, s8, 15                        # sign_a
    andi  t0, t0, 1
    srli  t1, s9, 15                        # sign_b
    andi  t1, t1, 1
    xor   s1, t0, t1                        # result_sign
    srli  t2, s8, 7                         # exp_a
    andi  t2, t2, 0xFF
    srli  t3, s9, 7                         # exp_b
    andi  t3, t3, 0xFF
    andi  t4, s8, 0x7F                      # mant_a
    andi  t5, s9, 0x7F                      # mant_b

    li    t6, 0xFF
    beq   t3, t6, div_b_special
    beq   t3, x0, div_b_zero_or_subn
    beq   t2, t6, div_a_special
    beq   t2, x0, div_a_zero_or_subn

div_common:
    bnez  t2, div_a_set1
    beqz  t4, div_result_zero
div_a_set1:
    ori   t4, t4, 0x80
    bnez  t3, div_b_set1
    beqz  t5, div_result_nan
div_b_set1:
    ori   t5, t5, 0x80

    # 16-step quotient（保守維持；V2 可縮 8-step）
    slli  s2, t4, 15                        # dividend
    add   s3, x0, t5                        # divisor
    li    s4, 0                             # quotient
    li    s5, 0                             # i
div_loop_i:
    li    t6, 16
    bge   s5, t6, div_qdone
    slli  s4, s4, 1
    li    t6, 15
    sub   t6, t6, s5
    sll   t6, s3, t6
    bgeu  s2, t6, div_sub
    j     div_next
div_sub:
    sub   s2, s2, t6
    ori   s4, s4, 1
div_next:
    addi  s5, s5, 1
    j     div_loop_i

div_qdone:
    sub   s5, t2, t3
    addi  s5, s5, 127
    beqz  t2, div_adj_a
    j     div_adj_b
div_adj_a:
    addi  s5, s5, -1
div_adj_b:
    beqz  t3, div_adj_b2
    j     div_norm
div_adj_b2:
    addi  s5, s5, 1

div_norm:
    li    t6, 0x8000
    and   t6, s4, t6
    bnez  t6, div_q_has1
div_q_shift:
    li    t6, 1
    bge   t6, s5, div_q_done               # if s5 <= 1
    li    s10, 0x8000
    and   s10, s4, s10
    bnez  s10, div_q_done
    slli  s4, s4, 1
    addi  s5, s5, -1
    j     div_q_shift
div_q_has1:
    srli  s4, s4, 8
div_q_done:
    andi  s4, s4, 0x7F

    li    t6, 0xFF
    bge   s5, t6, div_to_inf
    bge   x0, s5, div_result_zero

    slli  s1, s1, 15
    andi  s5, s5, 0xFF
    slli  s5, s5, 7
    or    a0, s1, s5
    or    a0, a0, s4
    j     div_epilogue

div_b_special:
    bnez  t5, div_ret_b
    slli  a0, s1, 15
    j     div_epilogue
div_b_zero_or_subn:
    beqz  t5, div_by_zero
    j     div_common
div_by_zero:
    beq   t2, x0, div_result_nan
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     div_epilogue
div_a_special:
    bnez  t4, div_ret_a
    li    t6, 0xFF
    beq   t3, t6, div_result_nan
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     div_epilogue
div_a_zero_or_subn:
    beqz  t4, div_result_zero
    j     div_common

div_result_zero:
    slli  a0, s1, 15
    j     div_epilogue
div_result_nan:
    li    a0, 0x7FC0
    j     div_epilogue
div_to_inf:
    slli  s1, s1, 15
    li    t6, 0x7F80
    or    a0, s1, t6
    j     div_epilogue
div_ret_a:
    add   a0, x0, s8
    j     div_epilogue
div_ret_b:
    add   a0, x0, s9
    j     div_epilogue

div_epilogue:
    lw    s10,28(sp)
    lw    s9, 24(sp)
    lw    s8, 20(sp)
    lw    s5, 16(sp)
    lw    s4, 12(sp)
    lw    s3,  8(sp)
    lw    s2,  4(sp)
    lw    s1,  0(sp)
    addi  sp, sp, 32
    ret

#============================================================
# sqrt_bf16   (sqrt(A))
# 使用 s2,s3,s4,s5,s6,s7,s8；二分法內聯 mid*mid（9步乘法）
#============================================================
sqrt_bf16:
    addi  sp, sp, -28
    sw    s2,  0(sp)
    sw    s3,  4(sp)
    sw    s4,  8(sp)
    sw    s5, 12(sp)
    sw    s6, 16(sp)
    sw    s7, 20(sp)
    sw    s8, 24(sp)

    slli  s8, a0, 16                        # A(16) 低位 → s8
    srli  s8, s8, 16

    srli  t0, s8, 15                        # sign
    andi  t0, t0, 1
    srli  t1, s8, 7                         # exp
    andi  t1, t1, 0xFF
    andi  t2, s8, 0x7F                      # mant

    li    t3, 0xFF
    bne   t1, t3, sqrt_chk_zero
    bnez  t2, sqrt_ret_a                    # NaN → A
    bnez  t0, sqrt_nan                      # -Inf → NaN
    add   a0, x0, s8                        # +Inf → A
    j     sqrt_epilogue

sqrt_chk_zero:
    beq   t1, x0, sqrt_zero                 # 0 / 次正規 → 0
    bnez  t0, sqrt_nan                      # 負 → NaN

    addi  s2, t1, -127                      # e = exp - bias
    ori   s3, t2, 0x80                      # m = 1.x
    andi  t3, s2, 1
    beqz  t3, sqrt_even
    slli  s3, s3, 1                         # odd exponent: m <<= 1, e--
    addi  s2, s2, -1
sqrt_even:
    srai  s4, s2, 1
    addi  s4, s4, 127                       # new_exp

    li    s5, 90                            # low
    li    s6, 256                           # high
    li    s7, 128                           # result

sqrt_bs_loop:
    blt   s6, s5, sqrt_bs_done              # low > high ?
    add   t3, s5, s6
    srli  t3, t3, 1                         # mid in t3

    # ---- 內聯 mid*mid（9步移位加法；mid ∈ [0..256]）----
    add   t4, x0, t3                        # multiplicand
    add   t5, x0, t3                        # multiplier
    li    t6, 0                             # acc = 0
    li    t0, 9
sqrt_mul9_loop:
    andi  t1, t5, 1
    beqz  t1, sqrt_mul9_skip
    add   t6, t6, t4
sqrt_mul9_skip:
    slli  t4, t4, 1
    srli  t5, t5, 1
    addi  t0, t0, -1
    bnez  t0, sqrt_mul9_loop

    srli  a0, t6, 7                         # sq = (mid^2)/128

    blt   s3, a0, sqrt_sq_too_big           # if m < sq → high = mid - 1
    add   s7, x0, t3                        # result = mid
    addi  s5, t3, 1                         # low = mid + 1
    j     sqrt_bs_loop
sqrt_sq_too_big:
    addi  s6, t3, -1
    j     sqrt_bs_loop

sqrt_bs_done:
    li    t3, 256
    blt   s7, t3, sqrt_norm_low_ok
    srli  s7, s7, 1
    addi  s4, s4, 1
sqrt_norm_low_ok:
    li    t3, 128
    bge   s7, t3, sqrt_pack
sqrt_shift_up:
    li    t3, 1
    bge   t3, s4, sqrt_pack
    slli  s7, s7, 1
    addi  s4, s4, -1
    blt   s7, t3, sqrt_shift_up

sqrt_pack:
    andi  s7, s7, 0x7F
    li    t3, 0xFF
    bge   s4, t3, sqrt_to_inf
    bge   x0, s4, sqrt_zero
    slli  s4, s4, 7
    or    a0, s4, s7
    j     sqrt_epilogue

sqrt_zero:
    li    a0, 0x0000
    j     sqrt_epilogue
sqrt_nan:
    li    a0, 0x7FC0
    j     sqrt_epilogue
sqrt_to_inf:
    li    a0, 0x7F80
    j     sqrt_epilogue
sqrt_ret_a:
    add   a0, x0, s8
    j     sqrt_epilogue

sqrt_epilogue:
    lw    s8,  24(sp)
    lw    s7,  20(sp)
    lw    s6,  16(sp)
    lw    s5,  12(sp)
    lw    s4,   8(sp)
    lw    s3,   4(sp)
    lw    s2,   0(sp)
    addi  sp,  sp, 28
    ret

#============================================================
# mul_u16：無號 16-bit 乘法（RV32I：移位＋加法）(保留以備他處使用)
#============================================================
mul_u16:
    li    t0, 0
mul16_loop:
    beq   a1, x0, mul16_done
    andi  t1, a1, 1
    beq   t1, x0, mul16_skip_add
    add   t0, t0, a0
mul16_skip_add:
    slli  a0, a0, 1
    srli  a1, a1, 1
    j     mul16_loop
mul16_done:
    add   a0, x0, t0
    ret
