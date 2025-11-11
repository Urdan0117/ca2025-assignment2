    .text
    .globl  main

# ----------------------
# tiny I/O helpers (Linux syscalls on rv32emu)

# a0 = const char* (C-string, without newline)
puts_cstr:
    addi  sp, sp, -16
    sw    ra, 12(sp)

    mv    a1, a0          # a1 = buf
    add   t0, x0, a1      # t0 = p
1:  lbu   t1, 0(t0)
    beqz  t1, 2f
    addi  t0, t0, 1
    j     1b
2:  sub   a2, t0, a1      # a2 = len
    li    a0, 1           # fd = 1 (stdout)
    li    a7, 64          # SYS_write
    ecall

    lw    ra, 12(sp)
    addi  sp, sp, 16
    ret



# a0: byte (0..255) -> print one character
put_char:
    addi  sp, sp, -16
    sb    a0, 0(sp)
    li    a0, 1
    addi  a1, sp, 0
    li    a2, 1
    li    a7, 64
    ecall
    addi  sp, sp, 16
    ret

# a0: digit 0..9 -> print ASCII
put_digit:
    addi  a0, a0, 48       # '0'
    tail  put_char         # jump to put_char (no return addr change)

# ----------------------
main:
    addi    x2, x2, -32
    sw      x8, 0(x2)
    sw      x9, 4(x2)
    sw      x18, 8(x2)
    sw      x19, 12(x2)
    sw      x20, 16(x2)

    li      x5, 0x15
    sw      x5, 20(x2)
    sw      x5, 24(x2)
    sw      x5, 28(x2)

    # BLANK 1-3: zero initial positions
    sw      x0, 20(x2)
    sw      x0, 24(x2)
    sw      x0, 28(x2)

    addi    x8, x0, 1          # step counter n from 1..7
game_loop:
    # BLANK 4: stop at 8
    addi    x5, x0, 8
    beq     x8, x5, finish_game

    # Gray(n) = n ^ (n>>1)
    # BLANK 5-6
    srli    x5, x8, 1
    xor     x6, x8, x5

    # previous Gray(n-1)
    addi    x7, x8, -1         # BLANK 7
    srli    x28, x7, 1         # BLANK 8
    xor     x7, x7, x28        # BLANK 9

    # changed bit
    xor     x5, x6, x7         # BLANK 10

    # find which disk moved
    addi    x9, x0, 0
    andi    x6, x5, 1          # BLANK 11
    bne     x6, x0, disk_found # BLANK 12

    addi    x9, x0, 1          # BLANK 13
    andi    x6, x5, 2          # BLANK 14
    bne     x6, x0, disk_found

    addi    x9, x0, 2          # BLANK 15

disk_found:
    # detect impossible multi-bit flip (bit0 & bit2)
    andi    x30, x5, 5         # BLANK 16
    addi    x31, x0, 5
    beq     x30, x31, pattern_match
    jal     x0, continue_move
pattern_match:
continue_move:

    # load current pos of that disk
    slli    x5, x9, 2          # BLANK 17: index*4
    addi    x5, x5, 20         # BLANK 18: base +20
    add     x5, x2, x5
    lw      x18, 0(x5)

    bne     x9, x0, handle_large

    # smallest disk moves +2 (mod 3)
    addi    x19, x18, 2        # BLANK 19
    addi    x6, x0, 3          # BLANK 20
    blt     x19, x6, display_move
    sub     x19, x19, x6
    jal     x0, display_move

handle_large:
    lw      x6, 20(x2)         # BLANK 21: reference = disk A pos
    addi    x19, x0, 3         # BLANK 22: 0+1+2
    sub     x19, x19, x18
    sub     x19, x19, x6

display_move:
    la      x20, obdata
    add     x5, x20, x18

    lbu     x11, 0(x5)         # BLANK 23
    li      x6, 0x6F           # BLANK 24
    xor     x11, x11, x6
    addi    x11, x11, -0x12    # BLANK 25

    add     x7, x20, x19
    lbu     x12, 0(x7)
    xor     x12, x12, x6
    addi    x12, x12, -0x12

    addi    x11, x18, 65       # 'A' + from_index (0/1/2 -> 'A'/'B'/'C' )
    addi    x12, x19, 65       # 'A' + to_index


    # print: "Move Disk " <#> " from " <A/B/C> " to " <A/B/C> "\n"
    la      a0, str1
    jal     ra, puts_cstr

    addi    a0, x9, 1          # 1..3
    jal     ra, put_digit

    la      a0, str2
    jal     ra, puts_cstr

    addi    a0, x18, 65         # 'A' + from_index
    jal     ra, put_char

    la      a0, str3
    jal     ra, puts_cstr

    addi    a0, x19, 65         # 'A' + to_index
    jal     ra, put_char

    li      a0, 10             # '\n'
    jal     ra, put_char


    # store new position
    slli    x5, x9, 2          # BLANK 26
    addi    x5, x5, 20
    add     x5, x2, x5
    sw      x19, 0(x5)         # BLANK 27

    addi    x8, x8, 1          # BLANK 28
    jal     x0, game_loop      # BLANK 29

finish_game:
    lw      x8, 0(x2)
    lw      x9, 4(x2)
    lw      x18, 8(x2)
    lw      x19, 12(x2)
    lw      x20, 16(x2)
    addi    x2, x2, 32

    li      a0, 0
    li      a7, 93             # exit(0)
    ecall

    .data
# encoded A/B/C with:  add 0x12 then xor 0x6F  -> 0x3C,0x3B,0x3A
obdata: .byte 0x3c, 0x3b, 0x3a
str1:   .asciz "Move Disk "
str2:   .asciz " from "
str3:   .asciz " to "
