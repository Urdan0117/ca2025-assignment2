# Makefile (放在 hw1_bf16/)
# 放在 Makefile 最上面
CROSS ?= $(firstword $(foreach p,riscv-none-elf riscv64-unknown-elf,$(if $(shell which $(p)-gcc 2>/dev/null),$(p))))
ifeq ($(CROSS),)
$(error RISC-V toolchain not found. Add to PATH or set CROSS=...)
endif

CC      := $(CROSS)-gcc
AS      := $(CROSS)-gcc
LD      := $(CROSS)-gcc
OBJDUMP := $(CROSS)-objdump
SIZE    := $(CROSS)-size


ARCH    := -march=rv32i_zicsr -mabi=ilp32
CFLAGS  := $(ARCH) -Os -ffreestanding -fno-builtin -fno-pic -mcmodel=medany -Wall -Wextra
ASFLAGS := $(ARCH)
LDFLAGS := $(ARCH) -nostdlib -static -Wl,-Map=test.map -T linker.ld

SRCS_S  := crt0.S hw2_bf16.S
OBJS    := $(SRCS_S:.S=.o)

all: test.elf
test.elf: $(OBJS) linker.ld
	$(LD) $(OBJS) $(LDFLAGS) -o $@
	$(SIZE) $@

%.o: %.S
	$(AS) $(ASFLAGS) -c $< -o $@

run: test.elf
	../../../build/rv32emu test.elf

dump: test.elf
	$(OBJDUMP) -d test.elf | less

check-isa: test.elf
	@$(OBJDUMP) -d test.elf | egrep -n "\b(mul|div|rem|f[A-Za-z])\b" && \
	  (echo ">> 發現 M/F 指令，請修正！"; exit 1) || \
	  (echo ">> 檢查通過：未發現 M/F 指令")

clean:
	rm -f $(OBJS) test.elf test.map
