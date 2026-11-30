# Testing the integer and FP8 implementations

The [main README](../README.md#tests-and-results) shows the results and matrix examples. The default design is the integer two-tile shuttle. `DESIGN=fp8` selects the preserved floating-point array, its reference and its known-answer cases.

Use Python 3.11 and Icarus Verilog 12 or later. From the repository root:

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

| Test | What it checks |
|---|---|
| Exhaustive operators | All 65,536 byte pairs exercise each five-stage multiplier and combinational adder, one pair per clock. Integer results wrap modulo 256; FP8 results follow E4M3 round-to-nearest-even with subnormals, infinities and NaNs. |
| Known answers | Five integer examples match the demo-board script. Seven FP8 examples cover rounding, cancellation, underflow, overflow, infinities/NaNs and signed zeros. Both sets check READY and VALID timing. |
| Random matrices | 256 pairs per design are compared with the numerical reference. The host inserts write stalls, writes while busy and reads results repeatedly and out of order. |
| Reset and deselection | Each control interrupts a frame at all 16 boundaries, from before the first byte to the completed result. After each interruption a fresh matrix with four distinct answers must pass. |
| Continuous writes | 32 frames follow each other at the earliest allowed edge with WRITE held high. All four outputs are checked before the next write. |

`tb.v` connects both sides of the bidirectional pins to a resolved `uio_pins` bus. The board drives bits 0–2; the chip controls its drivers through `uio_oe`. The interface tests check the actual bus values: status on bits 6–7, controls on bits 0–2, and high impedance on bits 3–5. During reset and deselection, all chip drivers must release the bus. An unexpected driven pin or a conflicting value fails the test.

The `test` workflow runs a job for each design, including the interface tests, exhaustive operators and identity/random examples. The `test-results-integer` and `test-results-fp8` artifacts contain `regression.fst` for the four interface tests, `tb.fst` for the matrix examples, and their result XML files. Separate build directories prevent reuse of the other design's compiled RTL. A local simulation replaces `test/tb.fst` and, unless `COCOTB_RESULTS_FILE` is specified, `test/results.xml`.

## Gate-level simulation

The `gds` workflow builds the integer design, repeats its interface and waveform tests on the generated gate netlist, and runs the physical checks and shuttle precheck. Download `gatelevel_test_results` for the regression and `gatelevel_matrix_examples` for the examples. The manual FPGA workflow is separate from ASIC verification.

For local integer gate simulation, download the GDS workflow's `tt_submission` artifact and extract it into `tt_submission/`. Set `PDK_ROOT` to the parent of `sky130A`, using the revision in the artifact's `pdk.json`.

```sh
cp tt_submission/tt_um_mmalpha.v test/gate_level_netlist.v
make -C test GATES=yes
python -m cocotb_tools.check_results test/results.xml
```

FP8 gate simulation requires an explicit path to the powered netlist from the [preserved FP8 build](https://github.com/Bynaryman/ttsky26e-mmalpha/tree/2a9b95d19c51dbd291e9b9978107b6046d427a12), with its matching PDK:

```sh
make -C test DESIGN=fp8 GATES=yes GATE_LEVEL_NETLIST=/absolute/path/to/fp8-netlist.v
python -m cocotb_tools.check_results test/results.xml
```

The gate simulations use unit-delay cell models. For either design, inspect the most recent run with `gtkwave test/tb.fst test/tb.gtkw`.

## Rebuild and check the layout

The GDS workflow uses the SKY26e shuttle flow, LibreLane 3.0.14 and sky130A/sky130_fd_sc_hd. The dev container pins tt-support-tools to `7d2d2ef5261eb1df16d0bc342834d48a8a276881`, the same revision used for GDS and precheck in CI. Its startup script preserves an existing `tt/` checkout or symlink.

For a local [Tiny Tapeout tool installation](https://tinytapeout.com/guides/local-hardening/), use that revision in `tt/` and run:

```sh
tt/tt_tool.py --pdk sky130A --check-docs --create-user-config
tt/tt_tool.py --pdk sky130A --harden
tt/tt_tool.py --pdk sky130A --create-tt-submission
python3 test/check_layout.py runs/wokwi/final/metrics.json
PDK_ROOT=/path/containing/sky130A test/postroute.sh runs/wokwi
```

The integer build uses a 12.5 ns routing target and a 0.40 ns transition target. Signoff uses the declared 20 ns period (50 MHz), with the shuttle's 4 ns input/output budgets and 0.75 ns transition limit.

The layout check requires the **1×2 die dimensions**, no lint or synthesis errors, no power-grid violations, and zero electrical and physical violations. It checks setup, hold, slew, capacitance and fanout at each of nine corners. The separate OpenSTA run uses extracted parasitics and fixed 4 ns I/O budgets at both 50 and 80 MHz. It writes eighteen reports in the run's `timing-check/` directory. The 80 MHz check is additional characterization; `info.yaml` declares 50 MHz.

## Capture the README waveforms

Install GTKWave for `fst2vcd` and the waveform viewer. With the integer powered netlist in `test/gate_level_netlist.v` and `PDK_ROOT` set:

```sh
make -C test GATES=yes COCOTB_TEST_MODULES=waveforms COCOTB_RESULTS_FILE=sim_build/waveform-results.xml
python -m cocotb_tools.check_results test/sim_build/waveform-results.xml
fst2vcd test/tb.fst > docs/waveforms/matrices.vcd
python test/plot_waveforms.py
gtkwave docs/waveforms/matrices.vcd test/tb.gtkw
```

For FP8, use the preserved FP8 powered netlist and the separate output directory:

```sh
make -C test DESIGN=fp8 GATES=yes GATE_LEVEL_NETLIST=/absolute/path/to/fp8-netlist.v COCOTB_TEST_MODULES=waveforms
python -m cocotb_tools.check_results test/results.xml
fst2vcd test/tb.fst > docs/waveforms/fp8/matrices.vcd
DESIGN=fp8 python test/plot_waveforms.py
```

Each capture contains an identity transaction followed by the seed-27 matrix pair. The plotter reads the VCD, checks the eight accepted bytes, seven-clock wait and four result bytes against the selected reference, then writes `identity.svg` and `random.svg`. Labels come from the trace. Times are relative to the first write of each transaction.

The integer test-output figure is also reproducible from actual logs:

```sh
mkdir -p test/output
make -C test GATES=yes > test/output/integer-gate.log 2>&1
python -m cocotb_tools.check_results test/results.xml
make -C test operators > test/output/integer-operators.log 2>&1
python test/render_test_output.py
```
