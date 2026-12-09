# Vivado implementation timing evidence

These two reports were generated from the implemented `signal_validator` design in Vivado 2017.4 on 2026-12-09. They are original exported tool outputs, not reconstructed measurements.

- `clocks.rpt`: system clock 125 MHz and debug JTAG clock 30.303 MHz.
- `timing_summary.rpt`: WNS +2.097 ns, WHS +0.043 ns, zero failing setup/hold endpoints; also identifies four input and five output ports without I/O delay constraints.

The reports validate the constrained implementation timing only. They do not independently establish external I/O timing margins.
