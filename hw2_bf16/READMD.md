# HW2 — BF16 on rv32emu (RV32I+Zicsr)

Build emulator once:
`make -C ../../../ ENABLE_EXT_M=0 ENABLE_EXT_F=0`

Build & run:
`make clean && make check-isa && make run`

ISA/ABI: `-march=rv32i_zicsr -mabi=ilp32` (no M/F).  
Syscalls: `write(64)`, `exit(93)` (replacing Ripes' 4/10).  
More details: <YOUR_HACKMD_LINK_HERE>
