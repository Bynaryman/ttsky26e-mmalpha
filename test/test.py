"""Check the published pin protocol at RTL and on the powered SKY130 netlist."""
import random
import sys
from pathlib import Path

import cocotb
from cocotb.task import bridge, resume
from cocotb.triggers import Timer

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "board"))
from bringup import check_vectors


async def pulse(dut):
    # Slow single-stepping gives the unit-delay gate models time to settle.
    await Timer(50, unit="ns")
    dut.clk.value = 1
    await Timer(50, unit="ns")
    dut.clk.value = 0


async def reset(dut):
    dut.clk.value = 0
    dut.ena.value = 1
    dut.rst_n.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    await pulse(dut)
    await pins(dut, enabled=False)
    dut.rst_n.value = 1
    await pins(dut, 0x40, 0)


async def pins(dut, status=0, data=0, enabled=True):
    await Timer(50, unit="ns")
    assert int(dut.uio_oe.value) == (0xc0 if enabled else 0)
    assert int(dut.uo_out.value) == data
    if enabled:
        assert int(dut.uio_out.value) & 0xc0 == status


def frame_for(a, b):
    return [v for k in range(2) for v in (a[0][k], a[1][k], b[k][0], b[k][1])]


def product(a, b):
    return [sum(a[i][k] * b[k][j] for k in range(2)) & 255
            for i in range(2) for j in range(2)]


async def transaction(dut, a, b, rng):
    for i, byte in enumerate(frame_for(a, b)):
        if i:
            await pins(dut, 0x40, 0)
        for _ in range(rng.randrange(3)):
            dut.ui_in.value = rng.randrange(256)
            dut.uio_in.value = rng.randrange(128) << 1  # WRITE low
            await pulse(dut)
        dut.ui_in.value = byte
        dut.uio_in.value = 1 | (rng.randrange(128) << 1)
        await pulse(dut)

    for _ in range(7):
        await pins(dut, 0, 0)
        # Attempts to load another frame while busy must be ignored.
        dut.ui_in.value = rng.randrange(256)
        dut.uio_in.value = 1 | (rng.randrange(128) << 1)
        await pulse(dut)

    expected = product(a, b)
    for sel in (3, 0, 2, 1, 3):
        dut.uio_in.value = sel << 1
        await pins(dut, 0xc0, expected[sel])
        await pulse(dut)  # No write; READY and VALID stay high.


@cocotb.test()
async def demo_board_known_answers(dut):
    """Execute the board's five known-answer transactions against real HDL pins."""
    await reset(dut)

    @resume
    async def write(byte, ctl):
        dut.ui_in.value = byte
        dut.uio_in.value = ctl

    @resume
    async def read():
        await Timer(50, unit="ns")
        assert int(dut.uio_oe.value) == 0xc0
        return int(dut.uio_out.value) & 0xc0, int(dut.uo_out.value)

    @resume
    async def tick():
        await pulse(dut)

    await bridge(check_vectors)(write, tick, read)


@cocotb.test()
async def random_frames_and_write_stalls(dut):
    """Compare all four outputs to direct modular matrix multiplication."""
    await reset(dut)
    rng = random.Random(260502)
    for case in range(256):
        a, b = ([[rng.randrange(256) for _ in range(2)] for _ in range(2)] for _ in range(2))
        try:
            await transaction(dut, a, b, rng)
        except AssertionError as error:
            raise AssertionError(f"matrix pair {case}, A={a}, B={b}") from error


@cocotb.test()
async def reset_and_deselection_recovery(dut):
    """Interrupt at every byte, pipeline age and completed-result boundary."""
    await reset(dut)
    rng = random.Random(27)
    for abort in (dut.rst_n, dut.ena):
        for edge_count in range(16):
            for i in range(edge_count):
                dut.ui_in.value = 0xff
                dut.uio_in.value = int(i < 8)
                await pulse(dut)
            abort.value = 0
            await pins(dut, enabled=False)
            await pulse(dut)
            dut.uio_in.value = 0
            abort.value = 1
            await pins(dut, 0x40, 0)
            await transaction(dut, [[128, 17], [255, 1]], [[1, 4], [128, 255]], rng)
