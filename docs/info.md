## How it works

This chip multiplies two 2×2 matrices using eight-bit floating-point numbers (FP8). It is the Tiny Tapeout implementation of MMAlpha Design02 from the paper. There are four processing elements, one for each result: C11, C12, C21 and C22. Each PE contains a five-stage multiplier, a combinational adder and an accumulator register. The chip occupies four tiles and is timed for 40 MHz.

The board sends the eight matrix values one byte at a time. The input buffer then feeds four operands per clock to the array for two clocks. Seven clocks after the last write, all four results are stored and can be read one byte at a time.

### Pins

| Pins | Direction at the chip | Meaning |
|---|---|---|
| UI[7:0] | Input | FP8 input byte |
| UO[7:0] | Output | Selected FP8 result, or zero when VALID is low |
| UIO0 | Input | WRITE: load a byte on a rising edge while READY is high |
| UIO[2:1] | Input | SELECT: 0 = C11, 1 = C12, 2 = C21, 3 = C22 |
| UIO[5:3] | Unused | Inputs ignored; chip output drivers disabled |
| UIO6 | Output | READY: another input byte can be accepted |
| UIO7 | Output | VALID: all four result bytes are available |

The board drives UIO0–2 with mask `0x07`; the chip drives UIO6–7 with mask `0xC0`. During reset or deselection, the chip releases all UIO pins. The separate `clk` and `rst_n` pins provide the clock and active-low reset. Apply reset through at least one rising edge.

### Byte order and handshake

Write A11, A21, B11, B12, A12, A22, B21, B22 in that order. Each rising edge with READY and WRITE high accepts one byte. WRITE low pauses a partial frame.

After the eighth write, READY goes low. Writes while busy are ignored. On the seventh rising edge after that write, READY and VALID go high together. Keep WRITE low and select the four results using UIO[2:1]. Selection needs no clock; allow the output to settle before reading. The next accepted write clears VALID. A reset or deselection sampled on a rising edge discards the transaction. Always apply a clocked reset after selecting the project.

### Floating-point values

Each byte has one sign bit, four exponent bits (bias 7) and three fraction bits. For example, `0x38` means 1, `0xB8` means −1 and `0x01` means 1/512. The largest finite value is 240 (`0x77`). `0x78` and `0xF8` mean positive and negative infinity, and NaN results use `0x7C`. Subnormal numbers and signed zeros are supported.

Each accumulator starts at +0. Each multiplication and addition rounds separately to the nearest FP8 value, with ties to even. This can give different results from computing a matrix product in full precision and rounding only once.

## How to test

The repository's `board/bringup.py` runs seven examples: identity, an asymmetric matrix pair, cancellation, underflow, overflow, infinities/NaNs and signed zeros. The same transactions pass in RTL and gate simulation. The script requires the matching shuttle firmware exposing `tt_um_mmalpha`.

For a first manual test:

1. Select the project and stop the automatic clock. Set the host UIO output-enable mask to `0x07`. Hold reset low and WRITE low through a rising edge, then release reset. Expect READY high, VALID low and zero data.
2. Use A = [[1, 2], [3, 4]] and B = [[5, 6], [7, 8]]. With WRITE high, send the eight hex bytes below, one per rising edge.

| Entry | A11 | A21 | B11 | B12 | A12 | A22 | B21 | B22 |
|---|---|---|---|---|---|---|---|---|
| Byte | 38 | 44 | 4A | 4C | 40 | 48 | 4E | 50 |

3. Lower WRITE and pulse seven clocks. Check that READY and VALID are both high.
4. With the clock stopped, select outputs 0 through 3 and read `5A`, `5B`, `63`, `64`. These are the rounded FP8 results 20, 22, 44 and 48.
5. For the paper's cancellation example, repeat with bytes `BA 01 38 78 39 80 39 00`. Expect `00 F8 01 78`. C11 is zero because 1.125 × 1.125 rounds to 1.25 before being added to −1.25.

## External hardware

Use the matching SKY130 Tiny Tapeout demo board and a USB connection. Turn off the input DIP switches when driving UI from the onboard microcontroller. Install `mpremote` on the host and run `mpremote run board/bringup.py` from the repository root. The script selects the design and single-steps the clock.
