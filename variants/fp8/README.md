# FP8 Design02

This is the four-PE floating-point implementation described in the article. The repository also contains the integer Design02 chosen for the two-tile shuttle. Both use a five-stage multiplier, a combinational adder and one feedback register per PE, with the same byte interface and seven-clock wait after the eighth input byte.

`array.sv` is preserved byte-for-byte from [the FP8 revision](https://github.com/Bynaryman/ttsky26e-mmalpha/tree/2a9b95d19c51dbd291e9b9978107b6046d427a12). It is compiled with the shared wrapper in `src/project.v`. `vectors.py` retains the seven floating-point known-answer cases, and `operators_tb.sv` checks all 65,536 operand pairs for each operator against `test/fp8.py`. The shared interface regression also checks 256 random matrix pairs, reset/deselection and continuous writes.

## Tests

From the repository root, with the test dependencies installed:

```sh
make -C test DESIGN=fp8
python -m cocotb_tools.check_results test/results.xml
make -C test DESIGN=fp8 operators
make -C test DESIGN=fp8 COCOTB_TEST_MODULES=waveforms
python -m cocotb_tools.check_results test/results.xml
```

GitHub CI runs these FP8 tests as a separate job alongside the integer tests. The GDS workflow builds the integer chip. To repeat FP8 gate simulation, use the powered netlist from the preserved FP8 revision and its matching SKY130 PDK:

```sh
make -C test DESIGN=fp8 GATES=yes GATE_LEVEL_NETLIST=/absolute/path/to/fp8-netlist.v
python -m cocotb_tools.check_results test/results.xml
```

An explicit netlist path is required for FP8 gate tests so the default integer netlist cannot be used accidentally. [Detailed testing instructions](../../test/README.md) describe the PDK setup and waveform capture. The [verification record](verification.json) retains the four-tile layout results and the latest interface regression hashes; the historical regression hashes refer to the original FP8 revision.

## Numerical format

Each byte has **1 sign bit, 4 exponent bits with bias 7, and 3 fraction bits**. `38` hex is 1, `B8` is −1 and `01` is 1/512. The largest finite value is 240 (`77`). `78` and `F8` represent infinities, and NaN results use `7C`. Signed zeros and subnormal numbers are supported. This encoding differs from finite-only E4M3FN.

Each PE starts at +0 and computes two separately rounded products and sums, using round-to-nearest with ties to an even significand. In the cancellation example, 1.125 × 1.125 rounds to 1.25 before being added to −1.25, producing +0. A fused calculation would instead give 0.015625. The known-answer tests cover this difference.

## Matrix waveforms

The waveforms were captured from the retained routed FP8 netlist with unit-delay SKY130 models. They show the actual accepted input bytes and selected output bytes. Extracted timing is checked separately at 40 MHz.

### Identity

```text
A = [ 1  0 ]    B = [  -1    1/512 ]    C = [  -1    1/512 ]
    [ 0  1 ]        [ 240       −0 ]        [ 240       +0 ]
```

The result bytes are **B8 01 77 00**. The last value becomes +0 because the accumulator starts at +0.

![FP8 identity matrix gate-level waveform.](../../docs/waveforms/fp8/identity.svg)

### Seed-27 random pair

```text
A = [ −3.5  −0.25 ]    B = [ 1      1 ]    C = [ −4.5  −3.25 ]
    [ −0.5      3 ]        [ 4  −1.25 ]        [   12     −4 ]
```

The result bytes are **C9 C5 54 C8**. For C21, the sum 11.5 rounds to 12 in E4M3.

![FP8 seed-27 random matrix gate-level waveform.](../../docs/waveforms/fp8/random.svg)

[Download the FP8 VCD](../../docs/waveforms/fp8/matrices.vcd?raw=1).
