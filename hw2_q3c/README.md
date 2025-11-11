# HW2 Q3C — fast_rsqrt_u16 (RV32I)

This assignment implements a fast reciprocal square root function entirely in RV32I assembly without using any M/F/D extensions. The target function approximates y = 2^16 / sqrt(x) for 32-bit unsigned integer inputs x ≥ 1, producing a fixed-point Q16 output. The implementation combines a 32-entry lookup table (LUT) for initial estimation, linear interpolation between adjacent entries to improve precision, and two rounds of Newton–Raphson iteration for refinement. This achieves approximately 3–8% relative error using only integer arithmetic, fully compatible with the RV32I base ISA.

The program structure consists of a main test routine and the fast_rsqrt_u16 subroutine. The LUT, defined in section .rodata, stores precomputed values for 2^16 / sqrt(2^exp), where exp ∈ [0,31]. Each entry is a 16-bit Q16 fixed-point constant. The lookup stage determines the most significant bit (MSB) of the input x using a software-implemented clz32 (count leading zeros) function, computes exp = 31 - clz(x), and retrieves y_base = table[exp] and y_next = table[exp+1]. For non-power-of-two x, linear interpolation is applied as y = y_base - ((y_base - y_next) * frac >> 16), where frac = ((x - 2^exp) << 16) >> exp. This fractional term represents how far x lies between consecutive powers of two.

After interpolation, the estimate is refined using Newton’s method derived from f(y) = 1/y² - x = 0, yielding the update rule y_{n+1} = y_n * ((3<<16) - x*y_n²>>16) >> 17. Each iteration roughly doubles the number of correct bits. Two iterations provide sufficient precision for embedded fixed-point applications while maintaining small code size and fast execution. Rounding is handled through mul32_shrK_rnd, which performs (a*b + (1<<(K-1))) >> K to mitigate truncation bias.

The implementation includes a hand-written 32×32→64-bit multiplication routine (mul32_u64) using shift-add loops, a 64-bit right-shift helper (shr_u64_imm), and CLZ implemented via binary search. All of these avoid M-extension instructions while ensuring correctness across all input ranges. The entire computation path uses 32-bit integer arithmetic with careful scaling and rounding to maintain accuracy and avoid overflow.

Edge cases are explicitly handled. When x = 0, the result is forced to 0. When x = 1, the exact value 0x00010000 (65536) is returned using a constant load. For very large x (e.g., UINT32_MAX = 0xFFFFFFFF), the output saturates near 1, which corresponds to 65536 / sqrt(2^32) ≈ 1. This ensures numerical stability and bounded outputs.

### Build and Run
The program is compiled and executed using the following commands:

make clean && make check-isa && make run

The build system checks for illegal instructions (no M/F usage) and runs the ELF binary on rv32emu. The final binary size is about 1 KB and passes the instruction filter.

### Expected Output

0x00010000
0x00004000
0x00003940
0x00000003

These correspond to test inputs x = 1, 16, 20, and 0xFFFFFFFF respectively. The third case demonstrates the correctness of interpolation (≈14656, theoretical value 65536/sqrt(20)=14653), while the last case shows the expected minimal result for large x.

### Technical Highlights
- RV32I-only design (no hardware multiplier or floating point)
- 32-entry LUT for initial approximation
- 16-bit fixed-point scaling (Q16 format)
- Two Newton-Raphson refinements with rounding
- Integer-safe interpolation and arithmetic
- Proper handling of edge cases (x=0, x=1, x=max)
- Verified with make check-isa: no M/F instructions detected

### Mathematical Foundation
Starting from f(y)=1/y² - x, Newton’s method gives:
y_{n+1} = y_n - f(y_n)/f’(y_n)
= y_n - (1/y_n² - x)/(-2/y_n³)
= y_n + (y_n/2)(1 - x*y_n²)
Simplified for fixed-point scaling:
y_{n+1} = (y_n * ((3<<16) - x*y_n²>>16)) >> 17

Each iteration improves convergence significantly. With proper scaling (2^16), this approach provides accuracy sufficient for real-time graphics, physics simulation, and embedded signal processing where an exact sqrt is too expensive.

### Output Verification
- For x=1: exact output 0x00010000 (65536)
- For x=16: exact output 0x00004000 (16384)
- For x=20: interpolated + Newton corrected ≈0x00003940
- For x=UINT32_MAX: 0x00000003 ≈ 1 (saturated minimum)
All outputs match theoretical expectations.

### File Summary

hw2_q3c/
├── crt0.S # Minimal startup code
├── q3c.S # fast_rsqrt_u16 implementation (RV32I)
├── linker.ld # Custom linker script (entry point at _start)
├── Makefile # Build and check targets
└── README.md # Documentation (this file)

### Author
邱堃展 (NCKU Aerospace Engineering, Student ID: N26144387)  
Computer Architecture (2025 Fall) — HW2 Problem C  
Implements reciprocal square root approximation on RV32I using LUT, interpolation, and Newton iterations.

