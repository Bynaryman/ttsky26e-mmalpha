# MMAlpha on Tiny Tapeout: a 2×2 FP8 matrix multiplier

![Chip interconnect artwork](docs/tinytapeout-custom.png)

## Introduction

With Patrice, we are taking a matrix multiplier from its equations all the way to a small chip. This repository is the Tiny Tapeout implementation: it computes **C = A × B for two 2×2 matrices**, using **8-bit floating-point values (FP8)** and **four processing elements**, one per result. The goal is to run the generated hardware on silicon and compare its results with the reference used in simulation.

Our article, *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*, explores how to design the arithmetic and the organization of the array together. Each output is a sum of products: operands have to reach the right processing element, and its partial sum has to be available for the next addition. Adding pipeline stages to an operator can shorten its clock period, but also delays its result. The array schedule has to account for that latency, so improving an operator alone does not necessarily make the whole matrix product faster.

MMAlpha starts from the matrix-product equations and determines where operations run, on which clock they run, and where values are stored or communicated. HAriCo generates the arithmetic operators for the chosen number format, and an MLIR pass partitions them into the requested pipeline stages. CIRCT assembles those operators with the scheduled registers, multiplexers and connections, then exports SystemVerilog. Yosys and OpenROAD turn that circuit into the SKY130 layout.

![Article diagram showing MMAlpha and HAriCo combining communication and arithmetic in CIRCT, with proposed cost feedback.](docs/paper/compiler-flow.png)

*The article illustrates this exchange with a binary16 fused multiply-add (FMA): three arithmetic cycles and a one-cycle link give four cycles between dependent updates. The dashed cost-feedback loop is future work. The chip below uses FP8 multiplication and addition with separate rounding.*

This repository contains the implementation called **Design02** in the article, its Tiny Tapeout interface and its verification. The compiler tools produce the array; the wrapper makes that array accessible through the chip's pins. The board test program reuses the known-answer matrix examples from simulation, so the generated design and the eventual silicon can be checked against the same answers.

## Chip architecture

Design02 has four processing elements (PEs), one per output of C = A × B. Each PE has its own five-stage FP8 multiplier, combinational FP8 adder and accumulator register. On two consecutive clocks, the array receives the operands for k = 1 and k = 2. A value from A is broadcast along its row; a value from B is broadcast along its column. Each PE keeps its own partial sum.

The article uses a 3×3 example to show these broadcasts and the inside of one PE:

![General matrix-multiplier diagram from the article: a 3×3 example with row and column broadcasts, and an enlarged PE showing multiplication, addition and feedback registers.](docs/paper/matmult-basis.png)

*This chip specializes that organization to **2×2 PEs**, with multiplier latency **L = 5**, one feedback register (**r = 1**) and a combinational adder. The dashed bars in the operators mark possible pipeline cuts.*

The array needs four input bytes at once. The Tiny Tapeout wrapper therefore collects eight bytes first, feeds the two sets of four operands to the array, and captures all four results. It then lets the board read one result byte at a time. This is the purpose of the buffers and output selector around the array.

The **2×2 array** contains four arithmetic PEs. Its **2×2 Tiny Tapeout footprint** occupies four tiles.

### HDL hierarchy

```text
tt_um_mmalpha                     Tiny Tapeout wrapper (src/project.v)
└── array_core: alpha_design      Generated array (src/array.sv)
    ├── 4 × e4m3_mul_w8_l5        Five-stage FP8 multipliers
    ├── 4 × e4m3_add_w8_l0        Combinational FP8 adders
    └── 4 feedback registers     One partial sum per PE
```

The input buffer, transaction controller and result bank belong to the wrapper. The arithmetic and partial-sum registers belong to the array. The four PEs are groups of operators and registers within `alpha_design`; the generated RTL does not introduce a separate PE module. The generated instance indices use the paper's processor coordinates (column, row), while the external selector presents results in the order C11, C12, C21, C22.

## Repository structure

The byte interface is in [src/project.v](src/project.v), the regression tests in [test/test.py](test/test.py), and the demo-board tests in [board/bringup.py](board/bringup.py).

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
  waveforms.py          Identity and seed-27 matrix transactions
  plot_waveforms.py      Render those transactions from the captured VCD
  check_layout.py        Reject timing, electrical and layout violations
  postroute.sh           Run the independent timing check across nine corners
  postroute.tcl          Load the netlist, constraints and extracted wire delays
  verification.json     Recorded results, versions and source/layout hashes
  README.md             Detailed test and build commands
  Makefile              Simulation and exhaustive-test targets
docs/
  info.md               Tiny Tapeout datasheet and board instructions
  tinytapeout-custom.png Introductory artwork
  fp8-testbench.png      Gate-level test-run screenshot
  paper/                Article figures: tool cooperation, array and routed layout
  waveforms/            Captured VCD and the two waveform plots
info.yaml               Shuttle metadata: top module, source files, pins, four tiles
.github/workflows/      RTL tests, GDS/gate/precheck jobs, docs and manual FPGA build
.devcontainer/          Development environment using the pinned shuttle tools
```

The next section presents the [tests and results](#tests-and-results): checks of the individual arithmetic operators, complete matrix transactions, and waveforms showing the input and output values. It also gives the commands to reproduce them. The remaining sections describe the [pin interface](#tiny-tapeout-io), the [FP8 encoding and rounding](#arithmetic-format), and the [physical implementation](#physical-implementation).

## Tests and results

[![RTL and arithmetic tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml)
[![GDS, timing, precheck and gate tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml)
[![Datasheet](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml)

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

### Reproducing the tests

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
| clk | Input | Rising-edge clock |
| rst_n | Input | Active-low reset, sampled on a rising clock edge |

The three Verilog ports **`uio_in`, `uio_out` and `uio_oe` represent the same eight physical UIO pins**. They are the input values, output values and direction controls for those pins. A 1 in `uio_oe` lets the chip drive that pin.

While selected and out of reset, the chip uses `uio_oe = 0xC0`, so it drives only READY and VALID. The board uses `uio_oe_pico = 0x07`, so it drives only WRITE and SELECT. These masks do not overlap. During reset or deselection the chip sets its mask to zero and releases all UIO pins. `ena` is supplied by the Tiny Tapeout selection logic; it does not consume another UI or UIO pin.

### Byte interface

Each rising edge with WRITE and READY high accepts one byte. WRITE low pauses a partially loaded frame. The byte order groups the operands for the first array cycle, then the second. For A = [[1, 2], [3, 4]] and B = [[5, 6], [7, 8]], the input is:

| Write number | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Entry | A11 | A21 | B11 | B12 | A12 | A22 | B21 | B22 |
| UI byte (hex) | 38 | 44 | 4A | 4C | 40 | 48 | 4E | 50 |

After the eighth write, READY goes low for **seven clocks** and writes are ignored. READY and VALID rise together when the four results are stored. SELECT values 0, 1, 2 and 3 expose C11, C12, C21 and C22 on UO. Selection is combinational and needs no clock edge.

For this example, the result bytes are **5A, 5B, 63, 64**, representing **20, 22, 44, 48**. These differ from the real-number product because each product and sum is rounded to FP8.

Results remain available until the next accepted write. With continuous writes, frames can start 15 clocks apart; all four results must be read before the next frame starts. A reset or deselection sampled on a rising edge discards the transaction. Once a clocked reset is released, READY is high, VALID is low and UO is zero.

[board/bringup.py](board/bringup.py) applies the same seven known-answer transactions used in simulation. The [datasheet](docs/info.md#how-to-test) contains the demo-board procedure and hardware requirements.

## Arithmetic format

An FP8 value occupies one byte: **1 sign bit, 4 exponent bits with bias 7, and 3 fraction bits**. For example, `38` hex represents 1, `B8` represents −1, and `01` represents 1/512. The largest finite value is 240 (`77`). The encodings `78` and `F8` represent infinities; NaN results use `7C`. Signed zeros and subnormal numbers are supported.

Each PE starts at +0 and computes two separately rounded products and sums. Rounding is to the nearest representable value, with ties going to an even significand. In the paper's cancellation example, 1.125 × 1.125 rounds to 1.25 before being added to −1.25, so the result is +0. A fused calculation would instead give 0.015625. This example is included in the board tests.

This encoding differs from the finite-only [E4M3FN format](https://onnx.ai/onnx/technical/float8.html) at the top of the range. The reference in [test/fp8.py](test/fp8.py) implements this chip's format.

## Physical implementation

The finished layout occupies **334.88 × 225.76 µm**, or four Tiny Tapeout tiles, using SKY130 HD cells. The declared clock is **40 MHz**, with 4 ns input and output delay budgets.

![Routed SKY130 layout from the article, with four PE regions outlined in yellow and the critical setup path highlighted in burgundy above an enlarged result flip-flop.](docs/paper/sky26e-fp8.png)

*Yellow contours mark the four PEs. The burgundy trace follows the worst setup path at 40 MHz, from the time counter to the register storing bit 0 of C11. That destination flip-flop is enlarged below the layout.*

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

Licensed under [Apache 2.0](LICENSE).
