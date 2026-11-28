# Testing the FP8 tile

The [main README](../README.md#tests-and-results) shows the test results and matrix examples. This file gives the commands to reproduce them. Use Python 3.11 and Icarus Verilog 12 or later. From the repository root:

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test operators
```

| Test | What it checks |
|---|---|
| Exhaustive operators | All 65,536 pairs exercise the five-stage multiplier and the combinational adder, one pair per clock. The reference uses exact integer arithmetic and rounds to the nearest representable magnitude. Every addition and multiplication must match bit for bit, including signed zero and NaN. |
| Demo board vectors | Seven hard-coded answers cover row and column order, rounding, cancellation, underflow, overflow, infinities and NaNs. The board script also checks READY and VALID timing. |
| Random matrices | 256 pairs of matrices are compared with the reference. The host inserts random write stalls, writes while busy and reads the results repeatedly and out of order. |
| Reset and deselection | Each control interrupts a frame at all 16 boundaries, from before the first byte to the completed result. After each interruption a fresh matrix with four distinct answers must pass. |
| Continuous writes | 32 frames follow each other at the earliest allowed edge with WRITE held high. All four outputs are checked before the next write. |

`tb.v` connects both sides of the bidirectional pins to a resolved `uio_pins` bus. The board drives bits 0–2; the chip controls its drivers through `uio_oe`. The interface tests check the actual bus values: status on bits 6–7, controls on bits 0–2, and high impedance on bits 3–5. During reset and deselection, all chip drivers must release the bus. An unexpected driven pin or a conflicting value fails the test.

The `test` workflow runs these RTL tests, the exhaustive operators and the identity/random waveform examples. Its `test-results` artifact contains `regression.fst` for the four interface tests and `tb.fst` for the two matrix examples. The `gds` workflow repeats both the interface tests and the identity/random examples on its generated gate netlist, and runs the layout checks and shuttle precheck. Download `gatelevel_test_results` for the interface regression and `gatelevel_matrix_examples` for the two examples. The FPGA workflow is manual and separate from ASIC verification.

The four pin tests also run on the powered gate netlist. Download the GDS workflow’s `tt_submission` artifact and extract it into `tt_submission/`. Set `PDK_ROOT` to the parent of `sky130A`, using the revision in the artifact’s `pdk.json`.

```sh
cp tt_submission/tt_um_mmalpha.v test/gate_level_netlist.v
make -C test GATES=yes
python -m cocotb_tools.check_results test/results.xml
```

The gate simulation uses unit-delay cell models. To see the pin transactions, open `test/tb.fst` with `gtkwave test/tb.fst test/tb.gtkw`.

## Rebuild and check the layout

The GDS workflow uses the SKY26e shuttle flow, LibreLane 3.0.14 and sky130A/sky130_fd_sc_hd. The dev container pins tt-support-tools to `7d2d2ef5261eb1df16d0bc342834d48a8a276881`, the same revision used for GDS and precheck in CI. Its startup script copies the tools into `tt/` only if that path does not exist; it preserves an existing checkout or symlink.

For a local [Tiny Tapeout tool installation](https://tinytapeout.com/guides/local-hardening/), use that revision in `tt/` and run:

```sh
tt/tt_tool.py --pdk sky130A --check-docs --create-user-config
tt/tt_tool.py --pdk sky130A --harden
tt/tt_tool.py --pdk sky130A --create-tt-submission
python3 test/check_layout.py runs/wokwi/final/metrics.json
PDK_ROOT=/path/containing/sky130A test/postroute.sh runs/wokwi
```

Routing uses a 20 ns clock target and a 0.50 ns transition target to leave margin for extraction. Signoff uses a 25 ns clock and the shuttle flow’s 0.75 ns transition limit.

The layout check requires the 2×2 die dimensions, no lint or synthesis errors, no power-grid violations, and zero electrical and physical violations. It checks setup, hold, slew, capacitance and fanout at each of nine corners. The separate OpenSTA run uses the extracted parasitics and keeps the shuttle's 4 ns I/O budgets at 40 MHz. It writes nine reports in the run's `timing-check/` directory.

## Capture the README waveforms

With the powered gate netlist in `test/gate_level_netlist.v` and `PDK_ROOT` set as above, run these commands from the repository root. The identity transaction comes first, followed by the matrix pair from seed 27. The test checks all eight result bytes against the E4M3 reference.

Install GTKWave for the `fst2vcd` converter and waveform viewer. The SVG plotter uses only the Python standard library.

```sh
make -C test GATES=yes COCOTB_TEST_MODULES=waveforms COCOTB_RESULTS_FILE=sim_build/waveform-results.xml
python -m cocotb_tools.check_results test/sim_build/waveform-results.xml
fst2vcd test/tb.fst > docs/waveforms/matrices.vcd
python test/plot_waveforms.py
gtkwave docs/waveforms/matrices.vcd test/tb.gtkw
```

The plots start at the first write of each transaction, at 0.20 µs and 2.50 µs in the full VCD. The host drives WRITE on UIO0 and SELECT on UIO[2:1]. The chip drives READY on UIO6 and VALID on UIO7.

`plot_waveforms.py` reads that VCD, checks the eight accepted input bytes, the seven-clock wait and the four result bytes, then writes `identity.svg` and `random.svg`. The plotted byte labels come from the trace.
