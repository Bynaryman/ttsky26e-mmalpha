# A two-tile FP8 matrix multiplier

This SKY130 chip multiplies two 2×2 matrices of FP8 E4M3 values. The output bytes are the entries C11, C12, C21 and C22 of the product matrix C = A × B. For example, C12 is the dot product of the first row of A and the second column of B.

The MMAlpha design in the IMPACT paper assigns one processing element to each entry of C. Its five-stage FP8 implementation takes four Tiny Tapeout tiles. To fit the same computation in two tiles, this version shares one five-stage HAriCo multiplier and one four-stage adder. The multiplier accepts the two terms for C11 on successive clocks, followed by the pairs for C12, C21 and C22. The frame uses the same byte order as the paper design. All four entries are ready to read **17 rising edges after the eighth input byte**.

## What the chip computes

Each byte has one sign bit, four exponent bits (bias 7) and three fraction bits. This is the E4M3 format with signed zero, subnormals, infinities (78 and F8 hex) and a canonical quiet NaN (7C hex). The largest finite value is 240. For each entry of C = A × B, start at +0, round each product to E4M3, then round each addition to E4M3. Ties go to the even significand.

One example from the paper makes the rounding easy to see. Take the row [−1.25, 1.125] and the column [1, 1.125]. The second product rounds to 1.25, so the chip returns exactly +0. Keeping the full product through the addition would give 0.015625. The board test includes this dot product.

Louis Ledoux and Patrice Quinton describe the original array in *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*. Its five-stage floating-point array occupied 52,104 µm² of standard cells and met 40 MHz in four tiles. The original integer Design02 and its layout figure are preserved in the [paper revision](https://github.com/Bynaryman/ttsky26e-mmalpha/tree/paper-design02).

## A first test on the board

Multiply A = [[1, 2], [3, 4]] by B = [[5, 6], [7, 8]]. Everything in the table below is a byte in **hex**.

| Write order | A11 | A21 | B11 | B12 | A12 | A22 | B21 | B22 |
|---|---|---|---|---|---|---|---|---|
| UI[7:0] | 38 | 44 | 4A | 4C | 40 | 48 | 4E | 50 |

1. Select `tt_um_mmalpha`, stop the clock and leave the input DIP switches off. Set the host UIO output-enable mask to `0x07`. Hold reset low and WRITE (UIO0) low through one rising edge, then release reset. READY (UIO6) should be high.
2. With READY high, put each byte on UI[7:0] and pulse the clock with WRITE high. WRITE low pauses a partial frame.
3. After the eighth write, lower WRITE. READY and VALID are low. Pulse 17 clocks. On that last rising edge READY and VALID (UIO7) both go high.
4. Select 0, 1, 2, 3 on UIO[2:1] and read UO[7:0] each time. Expect **5A, 5B, 63, 64**, which decode to **20, 22, 44, 48**. Reading needs no clock. The next accepted write clears VALID. With WRITE held high, frames start 25 clocks apart.

With the matching chip and shuttle firmware, the same test runs over USB along with six others. The script single-steps the clock and checks both status pins as well as the four result bytes.

```sh
python -m pip install mpremote
mpremote run board/bringup.py
```

## Gate-level waveforms

Each trace starts with the first input byte on UI[7:0]. Read the blue hex values at rising CLK edges while WRITE and READY are high. The eighth write starts the 17-clock wait. Once VALID rises, SELECT (UIO[2:1]) chooses which entry of C appears on UO[7:0]. The testbench stops the clock for these reads.

### Identity matrix

A is the identity (`38` is 1 and `00` is 0 in E4M3). B contains −1, 1/512, 240 and −0 in row order. The chip returns **`B8 01 77 00`**. The last entry is +0 because the accumulator starts at +0.

![Gate-level waveform for the identity matrix. The input bytes are 38 00 B8 01 00 38 77 80 and the result bytes are B8 01 77 00.](docs/waveforms/identity.svg)

### Seeded random matrices

With seed 27, the test multiplies **A = [[−3.5, −0.25], [−0.5, 3]]** by **B = [[1, 1], [4, −1.25]]**. It reads **`C9 C5 54 C8`**, or **C = [[−4.5, −3.25], [12, −4]]**. For C21, the two products are −0.5 and 12. Their sum, 11.5, rounds to 12 in E4M3.

![Gate-level waveform for the seeded matrix pair. The input bytes are C6 B0 38 38 A8 44 48 BA and the result bytes are C9 C5 54 C8.](docs/waveforms/random.svg)

Both captures use the routed SKY130 netlist with unit-delay cell models. [Download the pin trace for GTKWave](docs/waveforms/matrices.vcd?raw=1) · [Reproduce the captures](test/README.md#capture-the-readme-waveforms)

## The SKY130 layout

The tile measures **161.00 × 225.76 µm** (1×2). The routed design uses **20,493.4 µm²** of standard cells. The board target is **50 MHz**. Timing checks on the extracted layout used 4 ns input and output delay budgets at both 50 and 80 MHz. These are pre-silicon results.

| Clock | Worst setup slack over nine corners | Worst hold slack over nine corners |
|---|---:|---:|
| 50 MHz | +8.148 ns | +0.108 ns |
| 80 MHz | +0.648 ns | +0.108 ns |

The final layout has zero slew, capacitance and fanout violations. It passed detailed-route and Magic DRC, LVS, antenna checks and all 17 Tiny Tapeout prechecks.

[Explore the routed layout](https://bynaryman.github.io/ttsky26e-mmalpha/) · [Per-corner reports and layout hashes](test/verification.json)

## Running the tests

The four pin tests below ran on the routed SKY130 netlist. The last line shows the RTL check of all 65,536 input pairs for both E4M3 operators.

![Testbench output showing all four gate-level tests passing and an exhaustive pass for FP8 multiplication and addition](docs/fp8-testbench.png)

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test operators
```

The operator test tries every byte pair against an exact integer reference, once for multiply and once for add. The pin tests run on the RTL and the powered gate netlist. They cover the board examples, 256 random matrix pairs with write stalls, back-to-back frames, and reset or deselection at every clock boundary. [Test and layout build instructions](test/README.md)
