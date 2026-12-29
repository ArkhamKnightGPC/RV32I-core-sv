from pathlib import Path
import re
import struct
import subprocess
import tempfile

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

CLOCK_PERIOD_NS = 20  # 50MHz clock

IMEM_SIZE = 128
NOP_INSTR = 0x00000013
SIM_CYCLES = 32

REPO_ROOT = Path(__file__).resolve().parents[2]
SW_DIR = REPO_ROOT / "sw"
SPIKE_BIN = REPO_ROOT / "spike" / "build" / "install" / "bin" / "spike"
OBJCOPY_BIN = "riscv64-unknown-elf-objcopy"

# linker script's memory base & size
MEM_MAP = "0x00000000:0x10000"

COMMIT_REG_RE = re.compile(
    r"core\s+\d+:\s+\d+\s+0x[0-9a-fA-F]+\s+\(0x[0-9a-fA-F]+\)\s+x(\d+)\s+0x([0-9a-fA-F]+)"
)

def load_elf_instructions(elf_path: Path) -> list[int]:
    """Extract 32-bit little-endian instructions from an ELF file's .text section."""
    with tempfile.NamedTemporaryFile(suffix=".bin") as tmp:
        subprocess.run(
            [OBJCOPY_BIN, "-O", "binary", "--only-section=.text", str(elf_path), tmp.name],
            check=True,
        )
        raw = Path(tmp.name).read_bytes()

    if len(raw) % 4 != 0:
        raise ValueError(f"{elf_path.name}: .text size ({len(raw)}) is not a multiple of 4")

    return [word for (word,) in struct.iter_unpack("<I", raw)]


def write_imem(dut, program: list[int]) -> None:
    """Write a program into IMEM and pad the remaining slots with NOPs."""
    imem = dut.core_datapath.state_IMEM.imem_rom

    if len(program) > IMEM_SIZE:
        raise ValueError(
            f"Program has {len(program)} instructions, exceeding IMEM_SIZE={IMEM_SIZE}"
        )

    for i, instr in enumerate(program):
        imem[i].value = instr

    for i in range(len(program), IMEM_SIZE):
        imem[i].value = NOP_INSTR


def run_spike_expected_regs(elf_path: Path, max_instrs: int) -> dict[int, int]:
    """Run Spike on elf_path and return the expected GPR state (x0..x31)."""
    cmd = [
        str(SPIKE_BIN),
        "--isa=rv32i",
        f"-m{MEM_MAP}",
        "--log-commits",
        f"--instructions={max_instrs}",
        str(elf_path),
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    log_text = result.stderr + "\n" + result.stdout

    expected = {i: 0 for i in range(32)}
    for line in log_text.splitlines():
        match = COMMIT_REG_RE.search(line)
        if match:
            rd = int(match.group(1))
            val = int(match.group(2), 16) & 0xFFFFFFFF
            if rd != 0:
                expected[rd] = val
    return expected


def get_dut_regfile(dut) -> dict[int, int]:
    """Read x0..x31 from the DUT. Adjust the hierarchy path to match your RTL."""
    regs = dut.core_datapath.state_RegFile.regs
    dut_regs = {0: 0}
    for i in range(1, 32):
        val = regs[i].value
        dut_regs[i] = int(val) & 0xFFFFFFFF if val.is_resolvable else 0
    return dut_regs


@cocotb.test()
async def tests(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD_NS, units="ns").start())

    elf_files = sorted(SW_DIR.glob("*.elf"))
    assert elf_files, f"No .elf files found in {SW_DIR}"

    for elf_file in elf_files:
        dut._log.info(f"=== Running {elf_file.name} ===")
        program = load_elf_instructions(elf_file)

        dut.rst_n.value = 0
        dut.core_datapath.PC.value = 0

        write_imem(dut, program)
        await RisingEdge(dut.clk)
        dut.rst_n.value = 1

        for cycle in range(SIM_CYCLES):
            await RisingEdge(dut.clk)

            pc = dut.core_datapath.PC.value
            instr = dut.core_datapath.instruction.value

            pc_str = f"{int(pc):#010x}" if pc.is_resolvable else str(pc)
            instr_str = f"{int(instr):#010x}" if instr.is_resolvable else str(instr)

            dut._log.info(f"[{elf_file.name}] Cycle {cycle}: PC = {pc_str}, Instr = {instr_str}")

        expected_regs = run_spike_expected_regs(elf_file, max_instrs=SIM_CYCLES)
        actual_regs = get_dut_regfile(dut)

        mismatches = [
            f"x{i}: DUT={actual_regs[i]:#010x} != Spike={expected_regs[i]:#010x}"
            for i in range(32)
            if actual_regs[i] != expected_regs[i]
        ]
        assert not mismatches, (
            f"[{elf_file.name}] Register mismatch vs Spike:\n" + "\n".join(mismatches)
        )
        dut._log.info(f"[{elf_file.name}] PASS (all 32 registers match Spike)")