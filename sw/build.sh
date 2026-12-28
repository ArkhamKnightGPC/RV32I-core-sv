#!/usr/bin/env bash
set -euo pipefail

# Always run relative to the directory this script lives in (sw/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

LINKER_SCRIPT="link.ld"

# Auto-detect installed RISC-V GCC toolchain
if command -v riscv64-unknown-elf-gcc >/dev/null 2>&1; then
    CC="riscv64-unknown-elf-gcc"
elif command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
    CC="riscv32-unknown-elf-gcc"
else
    echo "Error: Neither riscv64-unknown-elf-gcc nor riscv32-unknown-elf-gcc was found in PATH." >&2
    exit 1
fi

if [[ ! -f "$LINKER_SCRIPT" ]]; then
    echo "Error: Linker script '$LINKER_SCRIPT' not found in $SCRIPT_DIR" >&2
    exit 1
fi

# Find all .s (and .S) files in sw/
shopt -s nullglob
asm_files=( *.s *.S )
shopt -u nullglob

if [[ ${#asm_files[@]} -eq 0 ]]; then
    echo "No .s files found in $SCRIPT_DIR"
    exit 0
fi

for src in "${asm_files[@]}"; do
    out="${src%.*}.elf"
    echo "Building $src -> $out"
    "$CC" -march=rv32i -mabi=ilp32 -nostdlib -T "$LINKER_SCRIPT" "$src" -o "$out"
done

echo "Done. Built ${#asm_files[@]} file(s)."