"""Exact E4M3 reference. Finite numbers are integral multiples of 2**-9."""
from bisect import bisect_left
from pathlib import Path
import sys

INF = 0x78
NAN = 0x7c


def units(code):
    exponent, fraction = divmod(code & 0x7f, 8)
    magnitude = fraction if exponent == 0 else (8 + fraction) << (exponent - 1)
    return -magnitude if code & 0x80 else magnitude


# Include the next power of two as a rounding endpoint for overflow.
GRID = tuple(units(code) for code in range(INF)) + (256 * 512,)
PRODUCT_GRID = tuple(value * 512 for value in GRID)


def nearest(value, grid, negative):
    upper = bisect_left(grid, abs(value))
    if upper >= len(grid):
        code = INF
    elif upper == 0:
        code = 0
    else:
        lower = upper - 1
        code = min((lower, upper), key=lambda i: (abs(grid[i] - abs(value)), i & 1))
    return code | (0x80 if negative else 0)


def mul(a, b):
    x, y = a & 0x7f, b & 0x7f
    sign = (a ^ b) & 0x80
    if max(x, y) > INF or (max(x, y) == INF and min(x, y) == 0):
        return NAN
    if max(x, y) == INF:
        return sign | INF
    return nearest(units(a) * units(b), PRODUCT_GRID, sign)


def add(a, b):
    x, y = a & 0x7f, b & 0x7f
    if max(x, y) > INF or (x == y == INF and a != b):
        return NAN
    if x == INF or y == INF:
        return a if x == INF else b
    total = units(a) + units(b)
    return nearest(total, GRID, total < 0 or a == b == 0x80)


def matrix(a, b):
    return [add(add(0, mul(a[i][0], b[0][j])), mul(a[i][1], b[1][j]))
            for i in range(2) for j in range(2)]


if __name__ == "__main__":
    with Path(sys.argv[1]).open("w") as vectors:
        for a in range(256):
            for b in range(256):
                vectors.write(f"{mul(a, b):02x}{add(a, b):02x}\n")
