# Budget long buffer trees and extracted routing during implementation.
# The interface keeps the shuttle's 4 ns input and output delay budgets.
set ::env(CLOCK_PERIOD) 12.5
set ::env(IO_DELAY_CONSTRAINT) [expr {400.0 / $::env(CLOCK_PERIOD)}]
source $::env(FALLBACK_SDC)
set_max_transition 0.40 [current_design]
set_max_fanout 6 [current_design]
