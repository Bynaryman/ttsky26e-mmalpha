# MMAlpha on Tiny Tapeout: a 2×2 matrix multiplier

![Chip interconnect artwork](docs/tinytapeout-custom.png)

## Introduction

With Patrice, we are taking a matrix multiplier from its equations all the way to a small chip. It computes **C = A × B for two 2×2 matrices**, with **four processing elements**, one per result. The goal is to run the generated hardware on silicon and compare its results with the reference used in simulation.

We built **both integer and floating-point versions**. The **shuttle implementation uses 8-bit integers and two Tiny Tapeout tiles**. The article's **FP8 E4M3 implementation** is also kept in this repository, with its generated RTL, testbench, waveforms and physical verification record. We chose integer for the shuttle to use two tiles instead of four and halve the tile cost. Both versions retain the four-PE array and five-stage multipliers.

Our article, *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*, explores how to design the arithmetic and the organization of the array together. Each output is a sum of products: operands have to reach the right processing element, and its partial sum has to be available for the next addition. Adding pipeline stages to an operator can shorten its clock period, but also delays its result. The array schedule has to account for that latency, so improving an operator alone does not necessarily make the whole matrix product faster.

MMAlpha starts from the matrix-product equations and determines where operations run, on which clock they run, and where values are stored or communicated. HAriCo generates the arithmetic operators for the chosen number format, and an MLIR pass partitions them into the requested pipeline stages. CIRCT assembles those operators with the scheduled registers, multiplexers and connections, then exports SystemVerilog. Yosys and OpenROAD turn that circuit into the SKY130 layout.

![Article diagram showing MMAlpha and HAriCo combining communication and arithmetic in CIRCT, with proposed cost feedback.](docs/paper/compiler-flow.png)

*The article illustrates this exchange with a binary16 fused multiply-add (FMA): three arithmetic cycles and a one-cycle link give four cycles between dependent updates. The dashed cost-feedback loop is future work. The two Design02 implementations here use separate multiplication and addition.*

The Tiny Tapeout wrapper makes the generated array accessible through the chip's pins. The board test program reuses the integer known-answer examples from simulation, so the generated design and the eventual silicon can be checked against the same answers.

## Chip architecture

Design02 has four processing elements (PEs), one per output of C = A × B. Each PE has its own five-stage multiplier, combinational adder and accumulator register. On two consecutive clocks, the array receives the operands for k = 1 and k = 2. A value from A is broadcast along its row; a value from B is broadcast along its column. Each PE keeps its own partial sum.

The article uses a 3×3 example to show these broadcasts and the inside of one PE:

![General matrix-multiplier diagram from the article: a 3×3 example with row and column broadcasts, and an enlarged PE showing multiplication, addition and feedback registers.](docs/paper/matmult-basis.png)

*Both implementations here specialize that organization to **2×2 PEs**, with multiplier latency **L = 5**, one feedback register (**r = 1**) and a combinational adder. The dashed bars in the operators mark possible pipeline cuts.*

The array needs four input bytes at once. The Tiny Tapeout wrapper therefore collects eight bytes first, feeds the two sets of four operands to the array, and captures all four results. It then lets the board read one result byte at a time. This is the purpose of the buffers and output selector around the array.

The **2×2 compute array** contains four arithmetic PEs. The integer chip's **1×2 Tiny Tapeout footprint** occupies two physical tiles.

### HDL hierarchy

```text
tt_um_mmalpha                     Tiny Tapeout wrapper (src/project.v)
└── array_core: alpha_design      Integer array (src/array.sv)
    ├── 4 × integer_mul_w8_l5     Five-stage 8-bit multipliers
    ├── 4 × integer_add_w8_l0     Combinational 8-bit adders
    └── 4 feedback registers     One partial sum per PE
```

The input buffer, transaction controller and result bank belong to the wrapper. The arithmetic and partial-sum registers belong to the array. The four PEs are groups of operators and registers within `alpha_design`; the generated RTL does not introduce a separate PE module. The generated instance indices use the paper's processor coordinates (column, row), while the external selector presents results in the order C11, C12, C21, C22.

The [FP8 array](variants/fp8/array.sv) has the same ports and schedule, with four `e4m3_mul_w8_l5` and four `e4m3_add_w8_l0` operators. It uses the same wrapper in simulation. The test build selects one array at a time; the shuttle build selects the integer array through `info.yaml`.

## Repository structure

```text
src/
  project.v             Shared Tiny Tapeout byte buffer, controller and selector
  array.sv              Generated integer Design02 array selected for the shuttle
  config.json           SKY130 placement, routing and cell-selection settings
  route.sdc             Constraints used to build the two-tile layout
  signoff.sdc           Constraints used to check the layout at 50 MHz
variants/fp8/
  array.sv              Preserved four-PE FP8 Design02 array
  vectors.py            Seven floating-point known-answer matrix transactions
  operators_tb.sv       Exhaustive FP8 multiplier and adder testbench
  verification.json     Four-tile FP8 physical results and current test hashes
  README.md             FP8 semantics, tests, waveforms and retained build
board/
  bringup.py            Five integer known-answer tests for the demo board
test/
  tb.v                  Shared RTL/gate testbench with resolved UIO pins
  test.py               Known answers, random frames, resets and continuous writes
  reference.py          Select integer or FP8 reference and example matrices
  integer.py / fp8.py    Independent numerical references for the two formats
  multiplier_tb.sv      Exhaustive integer multiplier and adder testbench
  waveforms.py          Identity and seed-27 matrix transactions for either design
  plot_waveforms.py     Render transactions from the captured gate-level VCD
  check_layout.py       Check two-tile dimensions, timing and physical rules
  postroute.sh / .tcl   Independent extracted timing checks at nine corners
  verification.json     Integer shuttle results and source/layout hashes
  README.md / Makefile  Test, waveform and layout build commands
docs/
  info.md               Integer shuttle datasheet and board instructions
  tinytapeout-custom.png Introductory artwork
  fp8-testbench.png      FP8 gate-level and exhaustive test output
  paper/                Article figures, including its four-tile FP8 layout
  waveforms/            Integer VCD and plots; FP8 examples in fp8/
info.yaml               Integer shuttle metadata: top module, sources, two tiles
.github/workflows/      Both RTL test suites; integer GDS, gates and prechecks
.devcontainer/          Development environment using the pinned shuttle tools
```

The next section presents the [tests and results](#tests-and-results): checks of the individual arithmetic operators, complete matrix transactions, and waveforms showing the input and output values. It also gives the commands to reproduce them. The remaining sections describe the [pin interface](#tiny-tapeout-io), the [arithmetic formats](#arithmetic-formats), and the [physical implementations](#physical-implementations).

## Tests and results

[![Integer and FP8 tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/test.yaml)
[![Integer GDS, timing, precheck and gate tests](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/gds.yaml)
[![Datasheet](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml/badge.svg?branch=main)](https://github.com/Bynaryman/ttsky26e-mmalpha/actions/workflows/docs.yaml)

The terminal output below comes from the **integer routed gate-level netlist**, followed by the exhaustive RTL operator test. The five named examples are the same transactions used by the demo-board script, with result bytes printed in hex.

```text
PASS zero C(hex): 00 00 00 00
PASS identity C(hex): 12 34 56 78
PASS asymmetric C(hex): 13 16 2B 32
PASS swap rows C(hex): 02 FF 80 01
PASS wraparound C(hex): 02 02 02 02

** TEST                                 STATUS  SIM TIME (ns)  REAL TIME (s)  RATIO (ns/s) **
** test.demo_board_known_answers         PASS       12700.00           0.03     490051.53  **
** test.random_frames_and_write_stalls   PASS      958000.00           0.88    1092879.01  **
** test.reset_and_deselection_recovery   PASS      149700.00           0.13    1133556.14  **
** test.continuous_writes                PASS       65800.00           0.06    1015345.47  **

** TESTS=4 PASS=4 FAIL=0 SKIP=0                   1186200.00           1.10    1077752.49  **

PASS all 65536 operand pairs for each 8-bit modular operator
```

| Check | Integer shuttle | Retained FP8 implementation |
|---|---|---|
| Known answers | 5 examples: zero, identity, four distinct outputs, row swap and wraparound | 7 examples: identity, rounding, underflow, overflow, infinities, NaNs and signed zero |
| Random matrices | 256 pairs with write stalls, busy writes and reordered reads pass | Same coverage, with exact E4M3 reference |
| Reset and deselection | Each of 16 transaction boundaries checked for both controls | Same coverage |
| Consecutive frames | 32 products with WRITE held high pass | Same coverage |
| Physical I/O directions | Resolved bus checks host/chip directions and unused pins | Same checks |
| Arithmetic operators | All 65,536 pairs pass for each multiplier and adder | All 65,536 pairs pass for each multiplier and adder |
| Gate-level regression | Four interface tests and identity/random examples pass | Four interface tests and identity/random examples pass on the retained FP8 netlist |
| Physical implementation | Two tiles, 50 MHz; nine timing corners and 17 prechecks pass | Four tiles, 40 MHz; nine timing corners and 17 prechecks pass |

Both designs were rechecked at RTL and gate level on 30 November 2026. CI runs the RTL, exhaustive arithmetic and waveform tests for **both** designs on every push. Its GDS workflow builds and checks the **integer shuttle**. These are simulation and layout results; testing fabricated silicon is still to come. The [integer record](test/verification.json) and [FP8 record](variants/fp8/verification.json) identify the sources and physical results.

### Integer identity matrix: input and output

Multiplying by the identity reproduces B:

```text
A = [ 1  0 ]    B = [ 18   52 ]    C = [ 18   52 ]
    [ 0  1 ]        [ 86  120 ]        [ 86  120 ]
```

The result bytes are **12 34 56 78** in hex.

![Integer identity matrix gate-level waveform, with all eight input bytes and four result bytes labelled.](docs/waveforms/identity.svg)

### Integer random matrices: input and output

This pair uses seed 27, drawing integer entries from 0 through 15:

```text
A = [ 15  8 ]    B = [ 2   2 ]    C = [ 94  110 ]
    [  9  6 ]        [ 8  10 ]        [ 66   78 ]
```

The result bytes are **5E 6E 42 4E** in hex.

![Seeded integer matrix gate-level waveform, with input and result bytes labelled.](docs/waveforms/random.svg)

In both traces, **UI** carries input bytes, **WRITE** accepts them on rising clock edges, and **UO** carries the selected result. **READY** says another byte can be written; **VALID** says the result can be read. There are seven rising edges between the eighth write and VALID. The clock is stopped while the test reads the four outputs.

These traces use the routed SKY130 netlist with unit-delay cell models. Timing at 50 MHz is checked separately with extracted wire delays. [Download the integer VCD for GTKWave](docs/waveforms/matrices.vcd?raw=1).

### Floating-point tests

The FP8 testbench and its original known-answer cases remain executable. This captured output shows the floating-point gate-level regression and exhaustive arithmetic checks:

![FP8 testbench output: four gate-level tests pass, then all 65,536 operand pairs pass for each E4M3 operator.](docs/fp8-testbench.png)

The [FP8 examples](variants/fp8/README.md#matrix-waveforms) include the identity matrix and the seed-27 matrix pair, with decoded values and both waveforms. They exercise the preserved floating-point RTL, independently of the integer shuttle build.

### Reproducing the tests

From the repository root, with Python 3.11 and Icarus Verilog 12 installed:

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test operators
make -C test DESIGN=fp8
python -m cocotb_tools.check_results test/results.xml
make -C test DESIGN=fp8 operators
```

[Gate simulation, waveform capture and layout build instructions](test/README.md) describe the remaining checks. Integer is the default; `DESIGN=fp8` selects the floating-point array and reference. CI publishes separate artifacts for the two designs.

## Tiny Tapeout I/O

Tiny Tapeout gives a design eight input pins, eight output pins and eight bidirectional pins, plus clock and reset. This project uses **21 of those 24 data/control pins**. The three unused pins are UIO3–5.

| Pins | Direction at the chip | Use |
|---|---|---|
| UI[7:0] | Input | One integer matrix value per accepted write |
| UO[7:0] | Output | One selected integer result; zero while no result is available |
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
| UI byte (hex) | 01 | 03 | 05 | 06 | 02 | 04 | 07 | 08 |

After the eighth write, READY goes low for **seven clocks** and writes are ignored. READY and VALID rise together when the four results are stored. SELECT values 0, 1, 2 and 3 expose C11, C12, C21 and C22 on UO. Selection is combinational and needs no clock edge.

For this example, the result bytes are **13, 16, 2B, 32** in hex, representing **19, 22, 43, 50**.

Results remain available until the next accepted write. With continuous writes, frames can start 15 clocks apart; all four results must be read before the next frame starts. A reset or deselection sampled on a rising edge discards the transaction. Once a clocked reset is released, READY is high, VALID is low and UO is zero.

[board/bringup.py](board/bringup.py) applies the same five integer known-answer transactions used in simulation. The [datasheet](docs/info.md#how-to-test) contains the demo-board procedure and hardware requirements.

## Arithmetic formats

The **integer shuttle** accepts bytes from 0 to 255. Multiplication and addition keep the low eight bits, so results wrap modulo 256. For example, a matrix filled with 255 multiplied by another matrix filled with 255 produces four bytes equal to 2: each product wraps to 1, then the two products add to 2. This is an explicit board test. The integer reference in [test/integer.py](test/integer.py) computes each full sum in Python and reduces it modulo 256.

The **FP8 variant** uses one sign bit, four exponent bits with bias 7, and three fraction bits. It supports subnormals, signed zeros, infinities and NaNs, with round-to-nearest, ties-to-even after each multiply and each add. It differs from finite-only E4M3FN. The [FP8 documentation](variants/fp8/README.md) describes the encoding and cancellation example; [test/fp8.py](test/fp8.py) is the exact numerical reference.

## Physical implementations

### Integer shuttle

The layout occupies **161.00 × 225.76 µm**, or **two Tiny Tapeout tiles**, using SKY130 HD cells. The declared clock is **50 MHz**, with 4 ns input and output delay budgets. The source and physical configuration are restored from the verified integer Design02 revision `8b73f45`.

| Integer routed design | Result |
|---|---|
| Standard-cell area | 27,043.4 µm² |
| Worst setup slack at 50 MHz | +8.796 ns |
| Worst hold slack | +0.104 ns |
| Additional check at 80 MHz: worst setup slack | +1.296 ns |
| Process/interconnect timing corners | 9 passing at both frequencies |
| Slew, capacitance and fanout violations | 0 |
| Routing DRC, Magic DRC, LVS and antenna violations | 0 |
| Tiny Tapeout prechecks | 17 passing |

Positive slack means the design meets the specified timing constraint. DRC checks layout rules; LVS checks that the layout implements the netlist. The 80 MHz result is an extracted timing check; the shuttle metadata declares 50 MHz. [Build details](test/README.md#rebuild-and-check-the-layout) · [Explore the shuttle layout](https://bynaryman.github.io/ttsky26e-mmalpha/)

### FP8 implementation from the article

The retained E4M3 layout occupies **334.88 × 225.76 µm**, or four tiles, with **55,535.8 µm²** of standard cells. It passes extracted timing at **40 MHz** across nine corners, electrical and physical checks, and all 17 prechecks. Its [verification record](variants/fp8/verification.json) is kept separately from the integer shuttle record.

![Four-tile FP8 layout from the article, with four PE regions outlined in yellow and the critical setup path highlighted in burgundy.](docs/paper/sky26e-fp8.png)

*This is the FP8 implementation shown in the article. Yellow contours mark its four PEs. The burgundy trace follows the worst setup path at 40 MHz, from the time counter to the register storing bit 0 of C11; that destination flip-flop is enlarged below the layout.*

Licensed under [Apache 2.0](LICENSE).
