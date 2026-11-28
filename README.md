# MMAlpha on Tiny Tapeout: a 2×2 FP8 matrix multiplier

The goal is to take the matrix-multiplication example from our work with Patrice on MMAlpha all the way to a chip we can test on a demo board. This repository contains the **four-PE Design02 array**, its Tiny Tapeout interface, and the tests for both the generated Verilog and the routed SKY130 circuit.

[![RTL and arithmetic tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml)
[![GDS, timing, precheck and gate tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml)
[![Datasheet](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml)

## Tests and results

The screenshot below is a run of the **routed gate-level netlist**. The seven named examples are the same transactions used by the demo-board script, with result bytes printed in hex. Below them, the four interface tests pass; the last line checks every possible pair of FP8 bytes for multiplication and addition.

![Actual testbench output: four gate-level tests pass, then all 65,536 operand pairs pass for each FP8 operator.](docs/fp8-testbench.png)

| Check | What is exercised | Result |
|---|---|---|
| Board examples | Identity, four distinct outputs, rounding, small values, overflow, infinities, NaNs and signed zero | 7 examples pass in RTL and gate simulation |
| Random matrices | 256 matrix pairs, pauses between writes, writes while busy, repeated and reordered reads | Pass in RTL and gate simulation |
| Reset and deselection | Interrupt at each of the 16 transaction boundaries, then start a fresh calculation | Pass in RTL and gate simulation |
| Consecutive frames | 32 matrix products with WRITE held high | Pass in RTL and gate simulation |
| Physical I/O directions | Board drives UIO0–2, chip drives UIO6–7, UIO3–5 stay undriven; reset releases chip outputs | Checked by the interface tests |
| FP8 arithmetic | All 65,536 byte pairs for each operator, compared bit for bit with an exact reference | Multiply and add pass |
| Layout | Timing at 40 MHz across 9 corners, electrical rules, DRC, LVS, antenna and 17 shuttle prechecks | Pass |

These are simulation and layout results. Testing the fabricated chip is still to come. The [verification record](test/verification.json) contains the source hashes, tool versions and measured timing results.

### Run the tests

From the repository root, with Python 3.11 and Icarus Verilog 12 installed:

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test operators
```

This runs the RTL and exhaustive arithmetic tests. [Gate simulation, waveform capture and layout build instructions](test/README.md) describe how to test the routed circuit too. GitHub Actions runs the RTL tests, the layout build and the gate-level tests on each push. The identity and random examples run on both RTL and the routed netlist; their waveforms and test results are saved as CI artifacts.

### Identity matrix: input and output

Multiplying by the identity should reproduce B. This example also checks a very small value, the largest finite value, and negative zero:

```text
A = [ 1  0 ]    B = [  -1    1/512 ]    C = [  -1    1/512 ]
    [ 0  1 ]        [ 240       −0 ]        [ 240       +0 ]
```

The result bytes are **B8 01 77 00**. The last value becomes +0 because each accumulator starts at +0.

![Identity matrix gate-level waveform, with all eight input bytes and four result bytes labelled.](docs/waveforms/identity.svg)

### Random matrices: input and output

This pair is generated with seed 27. Each product and sum is rounded to FP8:

```text
A = [ −3.5  −0.25 ]    B = [ 1      1 ]    C = [ −4.5  −3.25 ]
    [ −0.5      3 ]        [ 4  −1.25 ]        [   12     −4 ]
```

The result bytes are **C9 C5 54 C8**. For C21, the products are −0.5 and 12; their sum, 11.5, rounds to 12 in this format.

![Seeded random matrix gate-level waveform, with input and result bytes labelled.](docs/waveforms/random.svg)

In both traces, **UI** carries input bytes, **WRITE** accepts them on rising clock edges, and **UO** carries the selected result. **READY** says another byte can be written; **VALID** says the result can be read. There are seven rising edges between the eighth write and VALID. The clock is stopped while the test reads the four outputs. [Pin assignments](#tiny-tapeout-io) are below.

The traces come from the routed SKY130 netlist using unit-delay cell models. Timing at 40 MHz is checked separately with extracted wire delays. [Download the VCD for GTKWave](docs/waveforms/matrices.vcd?raw=1).

## From the paper to this chip

The experiment combines two parts: MMAlpha specifies the array and its schedule, and HAriCo generates arithmetic operators with the latency that schedule requests. The importer connects the operators in CIRCT and exports SystemVerilog. The paper is *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*.

This chip uses **Design02**, whose multiplier takes five pipeline stages. There are four processing elements (PEs), one per output of C = A × B. Each has its own multiplier, combinational adder and accumulator register. On two consecutive clocks, the array receives the operands for k = 1 and k = 2. A value from A is broadcast along its row; a value from B is broadcast along its column. Each PE keeps its own partial sum.

```text
                  column 1         column 2
                   B[k,1]           B[k,2]

row 1  A[1,k]      PE → C11          PE → C12
row 2  A[2,k]      PE → C21          PE → C22

Inside each PE:
    A, B  → five-stage FP8 multiplier → FP8 adder → accumulator
                                           ↑            │
                                           └────────────┘
```

The array needs four input bytes at once. The Tiny Tapeout wrapper therefore collects eight bytes first, feeds the two sets of four operands to the array, and captures all four results. It then lets the board read one result byte at a time. This is the purpose of the buffers and output selector around the array.

The generated array and original byte wrapper are preserved. The **2×2 array** describes the four arithmetic PEs; the **2×2 tile footprint** describes the area reserved on the shuttle. This FP8 implementation needs four tiles: the two-tile attempt failed placement at 143.5% utilization.

## Repository structure

Start with [src/project.v](src/project.v) to follow a transaction, [test/test.py](test/test.py) to see what is checked, and [board/bringup.py](board/bringup.py) to run the board examples.

```text
src/
  project.v             Tiny Tapeout top: byte buffer, controller, result selector
  array.sv              Generated Design02 array and its FP8 arithmetic modules
  config.json           SKY130 placement, routing and cell-selection settings
  route.sdc             Constraints used to build the layout
  signoff.sdc           Constraints used to check the finished layout at 40 MHz
board/
  bringup.py            Seven known-answer tests for the MicroPython demo board
test/
  tb.v                  RTL/gate testbench, including the physical UIO bus model
  test.py               Board vectors, random frames, reset and continuous writes
  fp8.py                Exact arithmetic reference for FP8 multiply, add and matrices
  multiplier_tb.sv      Exhaustive test of both arithmetic operators
  waveforms.py          Identity and seed-27 transactions shown above
  plot_waveforms.py      Render those transactions from the captured VCD
  check_layout.py        Reject timing, electrical and layout violations
  postroute.sh           Run the independent timing check across nine corners
  postroute.tcl          Load the netlist, constraints and extracted wire delays
  verification.json     Recorded results, versions and source/layout hashes
  README.md             Detailed test and build commands
  Makefile              Simulation and exhaustive-test targets
docs/
  info.md               Tiny Tapeout datasheet and board instructions
  fp8-testbench.png      Test-run screenshot shown above
  waveforms/            Captured VCD and the two waveform plots
info.yaml               Shuttle metadata: top module, source files, pins, four tiles
.github/workflows/      RTL tests, GDS/gate/precheck jobs, docs and manual FPGA build
.devcontainer/          Development environment using the pinned shuttle tools
```

The HDL hierarchy is `tt_um_mmalpha` in `project.v`, then its `array_core` instance of `alpha_design` in `array.sv`. That module instantiates four `e4m3_mul_w8_l5` and four `e4m3_add_w8_l0` operators, with four feedback registers. The generated instance indices follow the paper's processor coordinates (column, row); the external result selector uses C11, C12, C21, C22.

Build products such as `tt/`, `runs/`, `tt_submission/` and the copied gate netlist are ignored by Git. The old integer layout image in `docs/design02-paper-route.png` belongs to the [earlier integer experiment](https://github.com/Bynaryman/ttsky26e-mmalpha/tree/paper-design02). The [layout viewer](https://bynaryman.github.io/ttsky26e-mmalpha/) shows the current FP8 chip.

## Tiny Tapeout I/O

Tiny Tapeout gives a design eight input pins, eight output pins and eight bidirectional pins, plus clock and reset. This project uses **21 of those 24 data/control pins**. The three unused pins are UIO3–5.

| Pins | Direction at the chip | Use |
|---|---|---|
| UI[7:0] | Input | One FP8 matrix value per accepted write |
| UO[7:0] | Output | One selected FP8 result; zero while no result is available |
| UIO0 | Input | WRITE: accept UI on a rising edge when READY is high |
| UIO[2:1] | Input | SELECT: 0 = C11, 1 = C12, 2 = C21, 3 = C22 |
| UIO[5:3] | Unused | The chip never drives these pins and ignores their inputs |
| UIO6 | Output | READY: the input buffer can accept a byte |
| UIO7 | Output | VALID: the four stored results can be read |
| clk | Input | Clock; single-step it for the first board tests |
| rst_n | Input | Active-low reset; hold low through a rising clock edge |

The three Verilog ports **`uio_in`, `uio_out` and `uio_oe` represent the same eight physical UIO pins**. They are the input values, output values and direction controls for those pins. A 1 in `uio_oe` lets the chip drive that pin.

While selected and out of reset, the chip uses `uio_oe = 0xC0`, so it drives only READY and VALID. The board uses `uio_oe_pico = 0x07`, so it drives only WRITE and SELECT. These masks do not overlap. During reset or deselection the chip sets its mask to zero and releases all UIO pins. `ena` is supplied by the Tiny Tapeout selection logic; it does not consume another UI or UIO pin.

## First test on the demo board

The board script uses the same seven known-answer transactions as the simulation:

```sh
python -m pip install mpremote
mpremote run board/bringup.py
```

This needs the matching Tiny Tapeout board and shuttle firmware with `tt_um_mmalpha` available. Turn off the input DIP switches when the microcontroller drives UI. The script selects the design, stops the automatic clock, resets it and sets the host UIO mask to `0x07`.

To do one transaction by hand, multiply A = [[1, 2], [3, 4]] by B = [[5, 6], [7, 8]]. The byte order groups the operands for the first array cycle, then the second. All bytes below are **hex**:

| Write number | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Entry | A11 | A21 | B11 | B12 | A12 | A22 | B21 | B22 |
| UI byte | 38 | 44 | 4A | 4C | 40 | 48 | 4E | 50 |

1. With the clock stopped and WRITE low, hold reset low through a clock pulse, then release it. Expect READY = 1, VALID = 0 and UO = 0.
2. Set WRITE high. Put each byte on UI and pulse the clock once. WRITE low pauses a partially loaded frame.
3. After byte 8, lower WRITE and pulse **seven clocks**. READY and VALID rise together on the seventh edge. Writes during these seven clocks are ignored.
4. Keep WRITE low and select 0, 1, 2 and 3. Read **5A, 5B, 63, 64** from UO, which means **20, 22, 44, 48** in FP8. Selection needs no clock. Allow the output to settle before reading it.

These differ from the real-number product because the chip rounds each product and each sum to FP8. The results stay available until the next accepted write. Keep the clock stopped while reading during bring-up. With continuous writes, frames can start 15 clocks apart, but the controller must finish reading the previous result before accepting the next frame.

## Arithmetic format

An FP8 value occupies one byte: **1 sign bit, 4 exponent bits with bias 7, and 3 fraction bits**. For example, `38` hex represents 1, `B8` represents −1, and `01` represents 1/512. The largest finite value is 240 (`77`). The encodings `78` and `F8` represent infinities; NaN results use `7C`. Signed zeros and subnormal numbers are supported.

Each PE starts at +0 and computes two separately rounded products and sums. Rounding is to the nearest representable value, with ties going to an even significand. In the paper's cancellation example, 1.125 × 1.125 rounds to 1.25 before being added to −1.25, so the result is +0. A fused calculation would instead give 0.015625. This example is included in the board tests.

Use the byte encoding above when preparing data. In particular, software that uses the finite-only [E4M3FN format](https://onnx.ai/onnx/technical/float8.html) has different encodings at the top of the range. The reference in [test/fp8.py](test/fp8.py) implements this chip's format.

## Physical implementation

The finished layout occupies **334.88 × 225.76 µm**, or four Tiny Tapeout tiles, using SKY130 HD cells. The declared clock is **40 MHz**, with 4 ns input and output delay budgets.

| Final routed design | Result |
|---|---|
| Standard-cell area | 55,536 µm² |
| Worst setup slack at 40 MHz | +3.147 ns |
| Worst hold slack | +0.102 ns |
| Process/interconnect timing corners | 9 passing |
| Slew, capacitance and fanout violations | 0 |
| Routing DRC, Magic DRC, LVS and antenna violations | 0 |
| Tiny Tapeout prechecks | 17 passing |

Positive slack means the design meets the specified timing constraint. DRC checks layout rules; LVS checks that the layout implements the netlist. Cell selection and buffering were adjusted to close timing and electrical rules while retaining the paper's RTL. [Build details](test/README.md#rebuild-and-check-the-layout) · [Explore the layout](https://bynaryman.github.io/ttsky26e-mmalpha/)

## Sending this revision to the shuttle

The target is **SKY26e, SKY130, four tiles (`2x2`)**, with top module `tt_um_mmalpha`. The 40 MHz figure is the clock checked by static timing analysis; the demo-board script deliberately single-steps the clock for the first hardware tests.

1. Open the latest commit on `main` and check that `test`, `docs`, and `gds` are green. Inside `gds`, check `gds`, `gl_test`, `precheck`, and `viewer`.
2. In the [Tiny Tapeout submission app](https://app.tinytapeout.com/), select this repository for **SKY26e** and confirm the project has **four tiles** allocated.
3. Create or update the submission to use that passing revision. Check the commit and successful build shown by the app, and keep the submission receipt.

**A GitHub push does not update an existing shuttle submission.** Tiny Tapeout requires a new submission when you want to fabricate a newer revision ([submission FAQ](https://tinytapeout.com/faq/#which-of-my-builds-will-be-submitted-for-fabrication)). Passing CI establishes the repository's design checks; the submission app confirms which revision will actually go to fabrication.

Licensed under [Apache 2.0](LICENSE).
