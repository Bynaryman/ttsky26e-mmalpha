"""Select the numerical model and known answers for the HDL being tested."""
import os
from pathlib import Path
import random
import sys

ROOT = Path(__file__).resolve().parents[1]
DESIGN = os.environ.get("DESIGN", "integer")
sys.path.insert(0, str(ROOT / "board"))

if DESIGN == "integer":
    from integer import matrix
    from bringup import VECTORS
    BYTE_LABEL = "Integer bytes in hex"
elif DESIGN == "fp8":
    from fp8 import matrix, units
    sys.path.insert(0, str(ROOT / "variants" / "fp8"))
    from vectors import VECTORS
    BYTE_LABEL = "E4M3 bytes in hex"
else:
    raise ValueError(f"Unknown DESIGN={DESIGN!r}; choose integer or fp8")


def waveform_cases():
    rng = random.Random(27)
    if DESIGN == "integer":
        identity = [[1, 0], [0, 1]]
        operand = [[0x12, 0x34], [0x56, 0x78]]
        values = list(range(16))
    else:
        identity = [[0x38, 0], [0, 0x38]]
        operand = [[0xb8, 0x01], [0x77, 0x80]]
        # Exact quarter steps from -4 to +4, with a single zero.
        values = [x for x in range(256) if x != 0x80 and (x & 0x7f) < 0x78
                  and abs(units(x)) <= 4 * 512 and units(x) % 128 == 0]
    a, b = ([[rng.choice(values) for _ in range(2)] for _ in range(2)] for _ in range(2))
    return (("identity", identity, operand), ("random", a, b))
