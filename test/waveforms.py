"""Capture two slow, single-stepped transactions at the Tiny Tapeout pins."""
import cocotb
from cocotb.triggers import Timer

from reference import matrix, waveform_cases
from test import frame_for, pulse, reset


@cocotb.test()
async def identity_and_seeded_random(dut):
    for name, left, right in waveform_cases():
        await reset(dut)
        frame = frame_for(left, right)
        for byte in frame:
            assert int(dut.uio_out.value) & 0x40
            dut.ui_in.value = byte
            dut.uio_in.value = 1
            await pulse(dut)

        dut.uio_in.value = 0
        dut.ui_in.value = 0
        for _ in range(7):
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
