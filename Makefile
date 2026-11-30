PREFIX ?= arm-none-eabi-
CC := $(PREFIX)gcc
OBJCOPY := $(PREFIX)objcopy
OBJDUMP := $(PREFIX)objdump
SIZE := $(PREFIX)size
HOST_CC ?= gcc

CPUFLAGS := -mcpu=cortex-m3 -mthumb
CFLAGS := $(CPUFLAGS) -std=c11 -Os -g -ffreestanding -fdata-sections -ffunction-sections -Wall -Wextra -Werror
LDFLAGS := $(CPUFLAGS) -nostdlib -Wl,--gc-sections -Wl,-Map=build/firmware.map -T firmware/stm32f103c8.ld
SOURCES := firmware/main.c firmware/logic.c firmware/startup.s
OBJECTS := build/main.o build/logic.o build/startup.o

.PHONY: all clean test verify

all: build/firmware.elf build/firmware.bin build/firmware.hex build/firmware.lst

build:
	mkdir -p build

build/main.o: firmware/main.c firmware/logic.h | build
	$(CC) $(CFLAGS) -c $< -o $@

build/logic.o: firmware/logic.c firmware/logic.h | build
	$(CC) $(CFLAGS) -c $< -o $@

build/startup.o: firmware/startup.s | build
	$(CC) $(CPUFLAGS) -c $< -o $@

build/firmware.elf: $(OBJECTS) firmware/stm32f103c8.ld
	$(CC) $(LDFLAGS) $(OBJECTS) -o $@
	$(SIZE) $@

build/firmware.bin: build/firmware.elf
	$(OBJCOPY) -O binary $< $@

build/firmware.hex: build/firmware.elf
	$(OBJCOPY) -O ihex $< $@

build/firmware.lst: build/firmware.elf
	$(OBJDUMP) -d -S $< > $@

test: | build
	$(HOST_CC) -std=c11 -Wall -Wextra -Werror tests/test_logic.c firmware/logic.c -o build/host-tests
	./build/host-tests

verify: all
	@echo "=== ARM ELF architecture ==="
	file build/firmware.elf
	@echo "=== ARM ELF header ==="
	arm-none-eabi-readelf -h build/firmware.elf | grep -E 'Class:|Machine:|Entry point'
	@echo "=== Firmware file formats ==="
	file build/firmware.bin build/firmware.hex
	@echo "=== Segment sizes ==="
	$(SIZE) build/firmware.elf
	@echo "=== Artifacts ==="
	ls -lh build/firmware.elf build/firmware.bin build/firmware.hex build/firmware.map build/firmware.lst

clean:
	rm -rf build
