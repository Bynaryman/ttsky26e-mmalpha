# MMAlpha Design02 on SKY130

This chip implements the paper’s 2×2 FP8 matrix-multiplication array in a four-tile Tiny Tapeout footprint. It uses the RTL generated from Patrice Quinton’s MMAlpha Design02 schedule with E4M3 arithmetic.

There are four processing elements, one for each entry of C = A × B. Each PE has its own five-stage HAriCo multiplier, combinational FP8 adder and accumulator register. Row i receives Aik and column j receives Bkj on two successive clocks. The four PEs compute C11, C12, C21 and C22 concurrently.

The byte interface loads eight input values and captures four result values. READY and VALID rise **seven clocks after the eighth input byte**. The exported array and the original byte wrapper are preserved, with source hashes recorded in the [verification record](test/verification.json).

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
3. After the eighth write, lower WRITE. READY and VALID are low. Pulse seven clocks. On that last rising edge READY and VALID (UIO7) both go high.
4. Select 0, 1, 2, 3 on UIO[2:1] and read UO[7:0] each time. Expect **5A, 5B, 63, 64**, which decode to **20, 22, 44, 48**. Reading needs no clock. The next accepted write clears VALID. With WRITE held high, frames start 15 clocks apart.

With the matching chip and shuttle firmware, the same test runs over USB along with six others. The script single-steps the clock and checks both status pins as well as the four result bytes.

```sh
python -m pip install mpremote
mpremote run board/bringup.py
```

## Gate-level waveforms

Each trace starts with the first input byte on UI[7:0]. Read the blue hex values at rising CLK edges while WRITE and READY are high. The eighth write starts the seven-clock wait. Once VALID rises, SELECT (UIO[2:1]) chooses which entry of C appears on UO[7:0]. The testbench stops the clock for these reads.

### Identity matrix

A is the identity (`38` is 1 and `00` is 0 in E4M3). B contains −1, 1/512, 240 and −0 in row order. The chip returns **`B8 01 77 00`**. The last entry is +0 because the accumulator starts at +0.

![Gate-level waveform for the identity matrix. The input bytes are 38 00 B8 01 00 38 77 80 and the result bytes are B8 01 77 00.](docs/waveforms/identity.svg)

### Seeded random matrices

With seed 27, the test multiplies **A = [[−3.5, −0.25], [−0.5, 3]]** by **B = [[1, 1], [4, −1.25]]**. It reads **`C9 C5 54 C8`**, or **C = [[−4.5, −3.25], [12, −4]]**. For C21, the two products are −0.5 and 12. Their sum, 11.5, rounds to 12 in E4M3.

![Gate-level waveform for the seeded matrix pair. The input bytes are C6 B0 38 38 A8 44 48 BA and the result bytes are C9 C5 54 C8.](docs/waveforms/random.svg)

Both captures use the routed SKY130 netlist with unit-delay cell models. [Download the pin trace for GTKWave](docs/waveforms/matrices.vcd?raw=1) · [Reproduce the captures](test/README.md#capture-the-readme-waveforms)

## The SKY130 layout

The footprint is **334.88 × 225.76 µm** (2×2 Tiny Tapeout tiles). The declared clock is **40 MHz**, with 4 ns input and output delay budgets.

The unchanged Design02 FP8 array exceeded the available cell area in a 1×2 footprint. Placement reported 143.5% utilization. Four tiles provide room for the original array and the buffers needed for electrical and timing closure.

| Final routed design | Result |
|---|---|
| Standard-cell area | 55,536 µm² |
| Worst setup slack at 40 MHz | +3.147 ns |
| Worst hold slack | +0.102 ns |
| Timing corners | 9 passing |
| Slew, capacitance and fanout violations | 0 |
| Routing DRC, Magic DRC, LVS and antenna violations | 0 |

[Explore the routed layout](https://bynaryman.github.io/ttsky26e-mmalpha/) · [Verification results](test/verification.json)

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
