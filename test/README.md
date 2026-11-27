# Testing the FP8 tile

Use Python 3.11 and Icarus Verilog 12 or later. From the repository root:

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
| Exhaustive operators | All 65,536 pairs enter each pipeline, one per clock. The reference uses exact integer arithmetic and rounds to the nearest representable magnitude. Every addition and multiplication must match bit for bit, including signed zero and NaN. |
| Demo board vectors | Seven hard-coded answers cover row and column order, rounding, cancellation, underflow, overflow, infinities and NaNs. The board script also checks READY and VALID timing. |
| Random matrices | 256 pairs of matrices are compared with the reference. The host inserts random write stalls, writes while busy and reads the results repeatedly and out of order. |
| Reset and deselection | Each control interrupts a frame at all 26 boundaries, from before the first byte to the completed result. After each interruption a fresh matrix with four distinct answers must pass. |
| Continuous writes | 32 frames follow each other at the earliest allowed edge with WRITE held high. All four outputs are checked before the next write. |

The four pin tests also run on the powered gate netlist. Download the GDS workflow’s `tt_submission` artifact and extract it into `tt_submission/`. Set `PDK_ROOT` to the parent of `sky130A`, using the revision in the artifact’s `pdk.json`.

```sh
cp tt_submission/tt_um_mmalpha.v test/gate_level_netlist.v
make -C test GATES=yes
python -m cocotb_tools.check_results test/results.xml
```

The gate simulation uses unit-delay cell models. To see the pin transactions, open `test/tb.fst` with `gtkwave test/tb.fst test/tb.gtkw`.

## Rebuild and check the layout

The GDS workflow uses the SKY26e shuttle flow, LibreLane 3.0.14 and sky130A/sky130_fd_sc_hd. For a local Tiny Tapeout installation, use tt-support-tools revision `7d2d2ef5261eb1df16d0bc342834d48a8a276881` in `tt/` and run:

```sh
tt/tt_tool.py --pdk sky130A --check-docs --create-user-config
tt/tt_tool.py --pdk sky130A --harden
tt/tt_tool.py --pdk sky130A --create-tt-submission
python3 test/check_layout.py runs/wokwi/final/metrics.json
PDK_ROOT=/path/containing/sky130A test/postroute.sh runs/wokwi
```

The layout check requires the 1×2 die dimensions, zero electrical and physical violations, and passing setup and hold across nine corners. The separate OpenSTA run uses the extracted parasitics and keeps the shuttle's 4 ns I/O budgets at both 50 and 80 MHz. It writes eighteen reports in the run's `timing-check/` directory. [Tiny Tapeout local build guide](https://tinytapeout.com/guides/local-hardening/)
