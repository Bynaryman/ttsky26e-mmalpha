# One independent OpenSTA session per RC/PVT/period combination.
set top tt_um_mmalpha
set final $::env(FINAL_DIR)
set rc $::env(RC_CORNER)
set pvt $::env(PVT_CORNER)
set sta_report_default_digits 6
read_liberty /pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__${pvt}.lib
read_verilog $final/nl/$top.nl.v
link_design $top
set_cmd_units -time ns -capacitance pF -current mA -voltage V -resistance kOhm -distance um

# Retain the exported 4 ns I/O delays, propagated clock, uncertainty and loads.
set fd [open $final/sdc/$top.sdc]
set sdc [read $fd]
close $fd
if {[regsub -all -line {^(create_clock -name clk -period )20\.0000 } $sdc \
         "\\1$::env(TEST_PERIOD) " sdc] != 1} {
    error "Expected exactly one exported 20 ns clk definition"
}
eval $sdc
read_spef $final/spef/$rc/$top.$rc.spef
report_checks -path_delay max -format full_clock_expanded
report_checks -path_delay min -format full_clock_expanded
report_worst_slack -max
report_worst_slack -min
