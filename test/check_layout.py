"""Check the final LibreLane metrics for the 1x2 four-PE integer delivery target."""
import itertools
import json
import math
import sys
from pathlib import Path

metrics = json.loads(Path(sys.argv[1]).read_text())
if tuple(map(float, metrics["design__die__bbox"].split())) != (0, 0, 161.0, 225.76):
    sys.exit(f"Unexpected tile boundary {metrics['design__die__bbox']}")

for name in (
    "design__lint_error__count", "synthesis__check_error__count", "flow__errors__count",
    "design__power_grid_violation__count",
    "route__drc_errors", "magic__drc_error__count", "design__lvs_error__count",
    "antenna__violating__nets", "design__max_slew_violation__count",
    "design__max_cap_violation__count", "design__max_fanout_violation__count",
):
    if metrics[name] != 0:
        sys.exit(f"{name} = {metrics[name]}, expected zero")

for rc, pvt in itertools.product(("min", "nom", "max"), ("ff_n40C_1v95", "tt_025C_1v80", "ss_100C_1v60")):
    for check in ("slew", "cap", "fanout"):
        name = f"design__max_{check}_violation__count__corner:{rc}_{pvt}"
        if metrics[name] != 0:
            sys.exit(f"{name} = {metrics[name]}, expected zero")
    for check in ("setup", "hold"):
        name = f"timing__{check}__ws__corner:{rc}_{pvt}"
        slack = float(metrics[name])
        if not math.isfinite(slack) or slack < 0:
            sys.exit(f"{name} = {slack} ns")
print("PASS nine timing corners, electrical limits, power grid, antenna, DRC and LVS")
