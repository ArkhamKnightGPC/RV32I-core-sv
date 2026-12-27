from pathlib import Path
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

CLOCK_PERIOD_NS = 20  # 50MHz clock

IMEM_SIZE = 128
NOP_INSTR = 0x00000013

# Points to sw/ folder with RISC-V assembly programs we want to run
SW_DIR = Path(__file__).resolve().parents[2] / "sw"

def load_hex(filepath: Path) -> list[int]:
    """Read 32-bit hex instructions from a .hex file (one word per line)."""
    program = []
    with filepath.open("r") as f:
        for line in f:
            line = line.strip()
            # Skip blank lines and optional comments
            if not line or line.startswith(("//", "#")):
                continue
            program.append(int(line, 16))
    return program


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


@cocotb.test()
async def tests(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD_NS, unit="ns").start())

    hex_files = sorted(SW_DIR.glob("*.hex"))
    assert hex_files, f"No .hex files found in {SW_DIR}"

    for hex_file in hex_files:
        dut._log.info(f"=== Running {hex_file.name} ===")
        program = load_hex(hex_file)

        # Reset PC to 0 between programs (since core.sv has no reset port)
        dut.core_datapath.PC.value = 0

        # Load program into IMEM
        write_imem(dut, program)

        # Run for a few clock cycles
        for cycle in range(10):
            await RisingEdge(dut.clk)
            pc = dut.core_datapath.PC.value
            instr = dut.core_datapath.instruction.value

            pc_str = f"{int(pc):#010x}" if pc.is_resolvable else str(pc)
            instr_str = f"{int(instr):#010x}" if instr.is_resolvable else str(instr)
            dut._log.info(f"[{hex_file.name}] Cycle {cycle}: PC = {pc_str}, Instr = {instr_str}")
