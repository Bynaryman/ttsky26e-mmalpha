"""Reference for eight-bit matrix arithmetic: every result wraps modulo 256."""
from pathlib import Path
import sys


def mul(a, b):
    return (a * b) & 0xff


def add(a, b):
    return (a + b) & 0xff


def matrix(a, b):
    return [sum(a[i][k] * b[k][j] for k in range(2)) & 0xff
            for i in range(2) for j in range(2)]


if __name__ == "__main__":
    with Path(sys.argv[1]).open("w") as vectors:
        for a in range(256):
            for b in range(256):
                vectors.write(f"{mul(a, b):02x}{add(a, b):02x}\n")
