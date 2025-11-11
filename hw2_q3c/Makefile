CROSS   ?= riscv-none-elf-
CC      := $(CROSS)gcc
OBJDUMP := $(CROSS)objdump
SIZE    := $(CROSS)size

CFLAGS  := -march=rv32i_zicsr -mabi=ilp32 -nostdlib -static -Os
LDFLAGS := -Wl,-Map=test.map -T linker.ld

SRCS_S  := crt0.S q3c.S
OBJS    := $(SRCS_S:.S=.o)

all: run

check-isa: test.elf
	@$(OBJDUMP) -d -M no-aliases $< \
	| sed -n 's/^[[:space:]]*[0-9a-f]\+:[[:space:]]\+[0-9a-f ]\+[[:space:]]\+\([a-z.]\+\).*/\1/p' \
	| grep -E '^(mul|div|rem|f(add|sub|mul|div|sqrt|mv|sgnj|min|max|class|cvt|madd|msub|nmadd|nmsub))\b' >/dev/null && \
	  { echo ">> 偵測到 M/F 指令，請移除"; exit 1; } || \
	  echo ">> 檢查通過：未發現 M/F 指令"

%.o: %.S
	$(CC) $(CFLAGS) -c $< -o $@

test.elf: $(OBJS)
	$(CC) $(OBJS) $(CFLAGS) $(LDFLAGS) -o $@
	$(SIZE) $@

run: test.elf
	../../../build/rv32emu $<

clean:
	rm -f $(OBJS) test.elf test.map
