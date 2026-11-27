#!/bin/sh
# Usage: PDK_ROOT=/path/containing/sky130A test/postroute.sh [runs/wokwi]
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
run=${1:-runs/wokwi}
cd "$root"
test -f "$run/final/sdc/tt_um_mmalpha.sdc"
test -d "${PDK_ROOT:?Set PDK_ROOT to the directory containing sky130A}/sky130A"
mkdir -p "$run/timing-check"
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$(realpath "$PDK_ROOT"):/pdk:ro" -v "$root/test:/test:ro" \
    -v "$(realpath "$run/final"):/final:ro" -v "$(realpath "$run/timing-check"):/out" \
    -e FINAL_DIR=/final --entrypoint sh ghcr.io/librelane/librelane:3.0.14 -ec '
    for TEST_PERIOD in 20.0 12.5; do
        for RC_CORNER in min nom max; do
            for PVT_CORNER in ff_n40C_1v95 tt_025C_1v80 ss_100C_1v60; do
                export TEST_PERIOD RC_CORNER PVT_CORNER
                log=/out/${TEST_PERIOD}_${RC_CORNER}_${PVT_CORNER}.rpt
                sta -no_splash -exit /test/postroute.tcl > "$log" 2>&1
            done
        done
    done'
python3 - "$run/timing-check" <<'PY'
import itertools
import re
import sys
from pathlib import Path

passed = True
for period in ("20.0", "12.5"):
    setup, hold = [], []
    for rc, pvt in itertools.product(("min", "nom", "max"), ("ff_n40C_1v95", "tt_025C_1v80", "ss_100C_1v60")):
        report = Path(sys.argv[1]) / f"{period}_{rc}_{pvt}.rpt"
        data = report.read_text()
        if re.search(r"^Error[: ]", data, flags=re.M):
            sys.exit(f"OpenSTA error in {report}")
        for kind, values in (("max", setup), ("min", hold)):
            match = re.search(rf"^worst slack {kind} (-?\d+\.\d+)$", data, flags=re.M)
            if not match:
                sys.exit(f"Missing {kind} timing result in {report}")
            values.append(float(match[1]))
    print(f"{period} ns, nine corners: setup {min(setup):+.6f} ns, hold {min(hold):+.6f} ns")
    passed &= min(setup + hold) >= 0
sys.exit(0 if passed else 1)
PY
