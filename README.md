# MMAlpha 2×2 matrix multiplier for SKY130

This is Design02 from Louis Ledoux and Patrice Quinton’s IMPACT manuscript *From Equations to Transistors. Letting Polyhedral Synthesis and Arithmetic Generation Cooperate through MLIR*. The chip computes one 2×2 byte matrix product per transaction. Four processing elements fit in a **1×2 Tiny Tapeout footprint** measuring 161.00 × 225.76 µm. The SKY26e top module is `tt_um_mmalpha` and the declared clock is **50 MHz**.

## Shuttle candidate

The delivery layout on `main` keeps the paper’s array and wrapper byte-for-byte. During routing, the build targets a 12.5 ns clock and uses stronger buffers to meet transition, fanout and capacitance limits. Signoff uses the shuttle constraints. The tag `paper-design02` preserves the original layout configuration and the manuscript comparison appears below.

| Fresh SKY130 layout | Locally verified result |
|---|---:|
| Footprint / standard-cell area | 1×2 / 27,043.4 µm² |
| 50 MHz worst setup / hold, nine corners | +8.796 ns / +0.104 ns |
| 80 MHz worst setup / hold, same nine corners and 4 ns I/O budgets | +1.296 ns / +0.104 ns |
| Slew / fanout / capacitance violations | 0 / 0 / 0 |
| Detailed-route DRC / Magic DRC / LVS errors | 0 / 0 / 0 |
| Antenna-violating nets / shuttle prechecks passed | 0 / 17 of 17 |

The local run record includes GDS and powered-netlist hashes, the named tests and every timing corner. [Verification record](test/verification.json)

## What is on the chip

MMAlpha assigns output Cij to processor (j, i). In two successive clocks, row i receives Aik and column j receives Bkj for k = 1, 2. The generated HAriCo multiplier accepts a new operand pair each clock and splits its logic across five stages. The adder and local feedback register accumulate both products modulo 256. CIRCT emitted the array in [src/array.sv](src/array.sv). The [Tiny Tapeout wrapper](src/project.v) stores eight input bytes and captures four output bytes.

The first operand pair enters at Alpha time 1, the second at time 2, and the core result is valid at time 7. At the external pins, count **seven rising edges after the eighth byte is accepted**. On that seventh edge the wrapper captures all four results and raises VALID. The next clock can accept the first byte of another frame. With continuous writes, successive frames start 15 clocks apart.

### The comparison in the article

Both layouts below use the same byte interface and were routed at 50 MHz. The 80 MHz numbers are extracted static timing on those fixed layouts, across three interconnect and three process corners with the original 4 ns I/O budgets. Silicon frequency measurements are pending.

| Paper result | Design01 | Design02 (the RTL in this repository) |
|---|---:|---:|
| Multiplier latency | 1 clock | 5 clocks |
| Alpha output time for two input pairs | 3 | 7 |
| Standard-cell area | 16,587 µm² | 26,773 µm² |
| Worst setup slack at 50 MHz | +6.560 ns | +7.669 ns |
| Worst setup slack at 80 MHz | −0.940 ns | +0.169 ns |
| Worst hold slack at 80 MHz | +0.107 ns | +0.102 ns |

The one-stage core produces an isolated result in 40 ns at 50 MHz. The five-stage core takes 75 ns at 80 MHz from the first operand pair to its result, before interface overhead. Design02 was selected to demonstrate the pipelined arithmetic binding. The article’s 200 MHz result concerns the bare cores in ASAP7.

<img src="docs/design02-paper-route.png" width="390" alt="Routed paper layout with four processing elements labelled by matrix output and the enable-to-result path highlighted">

The article’s figure locates the four processing elements by output. The highlighted path runs from tile enable to the register capturing bit 1 of C12.

## First matrix on the board

Select `tt_um_mmalpha` on the matching shuttle. Set the input DIP switches off, stop the automatic clock and set the **host** bidirectional output-enable mask to `0x07`. Reset low through a rising edge, release reset, and check READY high and VALID low. The ASIC drives only bits 6 and 7 when selected and out of reset. Its output-enable mask is `0xc0`.

| Pin | Direction at ASIC | Use |
|---|---|---|
| UI[7:0] | Input | One matrix byte per accepted write |
| UIO0 | Input | WRITE, sampled on a rising edge while READY is high |
| UIO[2:1] | Input | Result selector 0, 1, 2, 3 for C11, C12, C21, C22 |
| UIO[5:3] | Unused | Leave undriven |
| UIO6 | Output | READY, the next rising edge can accept a byte |
| UIO7 | Output | VALID, all four result bytes are available |
| UO[7:0] | Output | Selected result byte, or zero while invalid |

For **A = [[1, 2], [3, 4]]** and **B = [[5, 6], [7, 8]]**, send the bytes below in decimal. Each column represents one accepted write.

| A11 | A21 | B11 | B12 | A12 | A22 | B21 | B22 |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 3 | 5 | 6 | 2 | 4 | 7 | 8 |

Lower WRITE and pulse seven clocks. Both status bits should now be high. Set UIO[2:1] to 0, 1, 2, 3 in turn. Read **19, 22, 43, 50**. Reads require no clock. The result stays valid until the first accepted byte of the next frame. Keeping WRITE high across an idle READY edge starts another frame.

### Run five known answers over USB

With firmware that lists the project and the matching ASIC board connected over USB, run the following from the repository root. The script selects the project, stops the automatic clock and single-steps the transactions. It reports the first incorrect status, cycle or result and releases the host bidirectional pins when finished. [Tiny Tapeout demo board guide](https://tinytapeout.com/guides/get-started-demoboard/)

```sh
python -m pip install mpremote
mpremote run board/bringup.py
```

| Board test | Expected output bytes (decimal, row-major) |
|---|---|
| Zero times a nonzero matrix | 0, 0, 0, 0 |
| Identity times a matrix with distinct bytes | 18, 52, 86, 120 |
| Asymmetric operands | 19, 22, 43, 50 |
| Swap rows with high-bit data | 2, 255, 128, 1 |
| All input bytes equal to 255 | 2, 2, 2, 2 |

## Verification

The [test instructions](test/README.md) cover RTL simulation, exhaustive arithmetic, powered gate-level simulation and the SKY26e build. The [shuttle datasheet](docs/info.md) describes the transaction without requiring Python. The board script’s pin transactions run in both RTL and gate simulation. Physical board bring-up requires fabricated silicon.

A local rebuild of the article route reproduced its 26,773.2 µm² standard-cell area and its worst setup/hold slack of +7.668860/+0.101554 ns at 50 MHz and +0.168860/+0.101554 ns at 80 MHz. It passed LVS and all 17 Tiny Tapeout prechecks. The extracted electrical report counted 427 transition, 30 fanout and 2 capacitance violations in the worst corner. These are independent of setup/hold and layout-rule checks.

The source SHA-256 values below identify the RTL used for manuscript result C30.

```text
6f3acbefdbe848b024f8180f402260163fcc9d3d5a36c5bb82233e22aa8e6d65  src/array.sv
5781d5856337e32c6c9e2991d3a0989b05ff56bc84846dad99d62ec1a93bc6e0  src/project.v
```
