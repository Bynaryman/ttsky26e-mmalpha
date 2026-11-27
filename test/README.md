# Run the matrix-multiplier tests

Run these commands from the repository root with Python 3.11 and Icarus Verilog 12 or later. The local verification used Icarus 13.

```sh
python3.11 -m venv .venv
. .venv/bin/activate
python -m pip install -r test/requirements.txt
make -C test
python -m cocotb_tools.check_results test/results.xml
make -C test multiplier
```

| Check | What a pass means |
|---|---|
| Demo board known answers | The five single-step board transactions return the expected bytes and the exact READY/VALID timing at the external pins. |
| Random frames and stalls | 256 reproducible matrix pairs match an independent dot-product model modulo 256. Random input changes, stalls, writes while busy and repeated out-of-order reads preserve the result. |
| Reset and deselection | Each control interrupts all 16 transaction boundaries, from an empty frame through a completed result. The output drivers release and a fresh frame succeeds in all 32 cases. |
| Exhaustive multiplier | All 65,536 byte operand pairs enter the generated multiplier on consecutive clocks and emerge with the correct low byte after five rising edges. |

The same three pin-level tests run on the routed netlist. After a local Tiny Tapeout build or after extracting its `tt_submission` artifact, point `PDK_ROOT` to the directory **containing** `sky130A`. Use the PDK version listed in the artifact’s `pdk.json`. Run the following commands.

```sh
cp tt_submission/tt_um_mmalpha.v test/gate_level_netlist.v
make -C test GATES=yes
python -m cocotb_tools.check_results test/results.xml
```

For a LibreLane run the equivalent powered netlist is `runs/wokwi/final/pnl/tt_um_mmalpha.pnl.v`. The functional cell models use unit delays. Extracted timing is a separate check. The last pin-level simulation writes `test/tb.fst`. Inspect CLK, WRITE, READY, VALID and UO together with `gtkwave test/tb.fst test/tb.gtkw`.

## Rebuild the physical layout

The project's `gds` workflow targets `ttsky26e`. It hardens the tile, runs the Tiny Tapeout precheck, and executes the pin tests on its own powered netlist. The `test` workflow exercises the generated RTL and exhaustive multiplier. For an existing local Tiny Tapeout tool installation, these commands reproduce the project setup from the repository root. The checkout at `tt/` should be tt-support-tools revision `7d2d2ef5261eb1df16d0bc342834d48a8a276881`. The hardening environment uses LibreLane 3.0.14 and sky130A/sky130_fd_sc_hd.

```sh
tt/tt_tool.py --pdk sky130A --check-docs --create-user-config
tt/tt_tool.py --pdk sky130A --harden
tt/tt_tool.py --pdk sky130A --create-tt-submission
```

The shuttle workflow produces the `tt_submission` artifact. Enable Actions on the hosted fork to run it. [Tiny Tapeout local build guide](https://tinytapeout.com/guides/local-hardening/)

To repeat the article’s two clock checks on the local route, keep the exported SDC, Liberty models and extracted parasitics together. This test holds the input and output budgets at 4 ns while changing the clock from 20 ns to 12.5 ns. It fails on missing reports or negative worst setup or hold slack at either frequency.

```sh
PDK_ROOT=/path/containing/sky130A test/postroute.sh runs/wokwi
```

The GDS workflow also checks that slew, fanout, capacitance, DRC, LVS and antenna counts are zero and that setup and hold pass in every corner. Repeat with `python3 test/check_layout.py runs/wokwi/final/metrics.json`.

The eighteen detailed reports are written under the selected run’s `timing-check/` directory.
