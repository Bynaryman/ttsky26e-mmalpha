## How it works

This chip implements the paper’s MMAlpha Design02 array with four processing elements in a 2×2 Tiny Tapeout footprint. Each PE computes one entry of the 2×2 matrix product using a five-stage multiplier, a combinational adder and a local accumulator register. Each multiplication and addition rounds separately to E4M3, nearest with ties to even. The initial sum is +0. The exponent bias is 7, subnormals are supported, and the encodings 0x78, 0xF8 and 0x7C mean positive infinity, negative infinity and quiet NaN respectively.

Each rising edge with READY (UIO6) and WRITE (UIO0) high accepts UI7…UI0. Write the eight bytes in this order: A11, A21, B11, B12, A12, A22, B21, B22. Lowering WRITE pauses a partial frame.

After the eighth write, READY goes low. On the seventh rising edge after that write, READY and VALID (UIO7) go high together. Writes while busy are ignored. Set UIO2…UIO1 to 0, 1, 2 or 3 to select C11, C12, C21 or C22 on UO7…UO0. Selection needs no clock. The results remain valid until the next accepted byte or a clocked reset or deselection. UO reads zero while VALID is low.

## How to test

1. Select the project and stop the automatic clock. Set the host bidirectional output-enable mask to 0x07. The host drives WRITE and the two select bits. Hold reset low with WRITE low through a rising edge, then release reset. Expect READY high, VALID low and zero data.
2. Multiply the rows [1, 2] and [3, 4] by the matrix with rows [5, 6] and [7, 8]. The eight input bytes in hex are 38, 44, 4A, 4C, 40, 48, 4E, 50. Hold each byte through one rising edge with WRITE high.
3. Lower WRITE and pulse seven clocks. Check that READY and VALID are high. Select outputs 0 through 3 and expect the hex bytes 5A, 5B, 63, 64. These decode to 20, 22, 44, 48.
4. To see separate rounding, repeat with the hex bytes BA, 01, 38, 78, 39, 80, 39, 00. Expect 00, F8, 01, 78. The first entry is zero because the product 1.125 × 1.125 rounds to 1.25 before it is added to −1.25.

Apply a clocked reset after selecting the project on a demo board. During reset or deselection the tile releases its bidirectional pins.

## External hardware

Use the matching SKY130 Tiny Tapeout demo board and a USB connection. Turn off the input DIP switches when driving the byte inputs from the onboard microcontroller.
