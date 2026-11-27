# A two-tile FP8 matrix multiplier

Patrice Quinton and I wanted to try the matrix product from our IMPACT paper on a chip we could plug in and test. Patrice’s MMAlpha schedule gives each of the four answers its own processing element. When we put E4M3 arithmetic in all four, the five-stage SKY130 version took four Tiny Tapeout tiles. We had two.

We kept the five-stage HAriCo multiplier and gave it all eight products to do, one per clock. We issue the two terms of C11 together, then the two for C12, C21 and C22. A shared four-stage adder picks up each pair of rounded products. The byte order at the pins is the same as in the paper. The price of sharing the arithmetic is visible on the board: you count **17 clocks after the last byte** to get all four answers.

— Louis Ledoux

## What the chip computes

Each byte has one sign bit, four exponent bits (bias 7) and three fraction bits. This is the E4M3 format with signed zero, subnormals, infinities (78 and F8 hex) and a canonical quiet NaN (7C hex). The largest finite value is 240. For each entry of C = A × B, start at +0, round each product to E4M3, then round each addition to E4M3. Ties go to the even significand.

One example from the paper makes the rounding easy to see. Take the row [−1.25, 1.125] and the column [1, 1.125]. The second product rounds to 1.25, so the chip returns exactly +0. Keeping the full product through the addition would give 0.015625. The board test includes this dot product.

The paper is *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*. Its five-stage floating-point array occupied 52,104 µm² of standard cells and met 40 MHz in four tiles. The original integer Design02 and its layout figure are preserved in the [paper revision](https://github.com/Bynaryman/ttsky26e-mmalpha/tree/paper-design02).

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

## The SKY130 layout

The tile measures **161.00 × 225.76 µm** (1×2). The routed design uses **20,493.4 µm²** of standard cells. We set the board target at **50 MHz** and also checked the extracted layout at 80 MHz. Both checks keep the input and output delay budgets at 4 ns. These are pre-silicon results.

| Clock | Worst setup slack over nine corners | Worst hold slack over nine corners |
|---|---:|---:|
| 50 MHz | +8.148 ns | +0.108 ns |
| 80 MHz | +0.648 ns | +0.108 ns |

The final layout has zero slew, capacitance and fanout violations. It passed detailed-route and Magic DRC, LVS, antenna checks and all 17 Tiny Tapeout prechecks.

[Explore the routed layout](https://bynaryman.github.io/ttsky26e-mmalpha/) · [Per-corner reports and layout hashes](test/verification.json)

## Running the tests

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test operators
```

The operator test tries every byte pair against an exact integer reference, once for multiply and once for add. The pin tests run on the RTL and the powered gate netlist. They cover the board examples, 256 random matrix pairs with write stalls, back-to-back frames, and reset or deselection at every clock boundary. [Test and layout build instructions](test/README.md)
