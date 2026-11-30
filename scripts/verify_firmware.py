"""Check firmware vector table, output formats, and size for STM32F103C8."""
from pathlib import Path
import struct

elf = Path("build/firmware.elf")
binary = Path("build/firmware.bin").read_bytes()
hex_content = Path("build/firmware.hex").read_text(encoding="ascii")
assert elf.read_bytes().startswith(b"\x7fELF"), "ELF magic missing"
assert 0 < len(binary) <= 64 * 1024, "Firmware exceeds 64 KiB flash"
initial_sp, reset_handler = struct.unpack_from("<II", binary, 0)
assert initial_sp == 0x20005000, f"Unexpected stack pointer: {initial_sp:#x}"
assert 0x08000000 <= (reset_handler & ~1) < 0x08010000, f"Reset vector outside flash: {reset_handler:#x}"
assert reset_handler & 1, "Reset vector must be Thumb"
assert hex_content.startswith(":"), "Intel HEX has invalid format"
assert ":00000001FF" in hex_content, "Intel HEX EOF record missing"
print(f"FIRMWARE VERIFICATION PASS: bin_size={len(binary)} bytes")
print(f"VECTOR TABLE PASS: SP={initial_sp:#010x}, Reset_Handler={reset_handler:#010x}")
print("INTEL HEX PASS: records and EOF present")
