"""Capture two slow, single-stepped transactions at the Tiny Tapeout pins."""
import random

import cocotb
from cocotb.triggers import Timer

from fp8 import matrix, units
from test import frame_for, pulse, reset


@cocotb.test()
async def identity_and_seeded_random(dut):
    identity = [[0x38, 0], [0, 0x38]]
    # The same identity case used for board bring-up, including signed zero.
    operand = [[0xb8, 0x01], [0x77, 0x80]]

    rng = random.Random(27)
    # All E4M3 quarter steps from -4 through +4, with a single zero.
    values = [x for x in range(256) if x != 0x80 and (x & 0x7f) < 0x78
              and abs(units(x)) <= 4 * 512 and units(x) % 128 == 0]
    a, b = ([[rng.choice(values) for _ in range(2)] for _ in range(2)] for _ in range(2))

    for name, left, right in (("identity", identity, operand), ("random", a, b)):
        await reset(dut)
        frame = frame_for(left, right)
        for byte in frame:
            assert int(dut.uio_out.value) & 0x40
            dut.ui_in.value = byte
            dut.uio_in.value = 1
            await pulse(dut)

        dut.uio_in.value = 0
        dut.ui_in.value = 0
        for _ in range(17):
            assert int(dut.uio_out.value) & 0xc0 == 0
            await pulse(dut)

        expected = matrix(left, right)
        observed = []
        for select in range(4):
            dut.uio_in.value = select << 1
            await Timer(150, unit="ns")
            assert int(dut.uio_out.value) & 0xc0 == 0xc0
            observed.append(int(dut.uo_out.value))
        assert observed == expected
        dut._log.info("%s: UI %s, C %s", name, bytes(frame).hex(" "), bytes(observed).hex(" "))
