# Check the four-PE Design02 route at 40 MHz with 4 ns I/O budgets.
set ::env(IO_DELAY_CONSTRAINT) [expr {400.0 / $::env(CLOCK_PERIOD)}]
source $::env(FALLBACK_SDC)
set_max_transition 0.75 [current_design]
