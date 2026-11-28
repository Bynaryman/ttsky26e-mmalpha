"""Single-step the MMAlpha tile on a Tiny Tapeout MicroPython demo board."""

# Each frame is in pin order. Each answer is (C11, C12, C21, C22).
BUSY_CLOCKS = 7
VECTORS = (
    ("identity", (0x38, 0, 0xb8, 0x01, 0, 0x38, 0x77, 0x80), (0xb8, 0x01, 0x77, 0)),
    ("asymmetric", (0x38, 0x44, 0x4a, 0x4c, 0x40, 0x48, 0x4e, 0x50), (0x5a, 0x5b, 0x63, 0x64)),
    ("round each product", (0xba, 0x01, 0x38, 0x78, 0x39, 0x80, 0x39, 0), (0, 0xf8, 0x01, 0x78)),
    ("underflow ties", (1, 3, 0x30, 0xb0, 0, 0, 0, 0), (0, 0, 2, 0x82)),
    ("overflow and invalid", (0x77, 0, 0x40, 0x78, 0, 0, 0x38, 0x38), (0x78, 0x78, 0, 0x7c)),
    ("NaN and opposite infinities", (0x78, 0x7f, 0x38, 0xb8, 0xf8, 0, 0x38, 0xb8), (0x7c,) * 4),
    ("signed zeros", (0x80, 0, 0x38, 0xb8, 0x80, 0, 0x38, 0xb8), (0,) * 4),
)


def check_vectors(write, pulse, read):
    """Drive the same pin transactions on the board and in gate simulation."""
    for name, frame, expected in VECTORS:
        for i, byte in enumerate(frame):
            status, _ = read()
            if not status & 0x40:
                raise RuntimeError("%s byte %d: READY low (0x%02x)" % (name, i, status))
            write(byte, 1)
            pulse()

        write(0, 0)
        for cycle in range(BUSY_CLOCKS):
            status, _ = read()
            if status != 0:
                raise RuntimeError("%s busy cycle %d: status 0x%02x" % (name, cycle + 1, status))
            pulse()

        status, _ = read()
        if status != 0xc0:
            raise RuntimeError("%s after compute: status 0x%02x" % (name, status))
        actual = []
        for select in range(4):
            write(0, select << 1)
            actual.append(read()[1])
        if tuple(actual) != expected:
            raise ValueError("%s: read %s, expected %s" % (name, actual, expected))
        print("PASS %s C(hex): %s" % (name, " ".join("%02X" % byte for byte in actual)))


def run():
    from ttboard.demoboard import DemoBoard
    from ttboard.mode import RPMode

    tt = DemoBoard.get()
    tt.mode = RPMode.ASIC_RP_CONTROL
    tt.uio_oe_pico.value = 0
    tt.shuttle.tt_um_mmalpha.enable()
    tt.clock_project_stop()
    tt.reset_project(True)
    tt.uio_oe_pico.value = 0x07  # Only WRITE and the two select pins.
    try:
        def write(byte, control):
            tt.ui_in.value = byte
            tt.uio_in.value = control

        def read():
            return tt.uio_out.value & 0xc0, tt.uo_out.value

        write(0, 0)
        tt.clock_project_once()
        tt.clock_project_once()
        tt.reset_project(False)
        if read() != (0x40, 0):
            raise RuntimeError("Expected READY high, VALID low and zero data after reset")
        check_vectors(write, tt.clock_project_once, read)
    finally:
        tt.uio_in.value = 0
        tt.reset_project(True)
        tt.clock_project_once()
        tt.uio_oe_pico.value = 0


if __name__ == "__main__":
    run()
