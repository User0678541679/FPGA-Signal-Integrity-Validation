
# FPGA-Based Digital Interface & Signal Integrity Validation

## Project Overview

This independent engineering project investigates the effects of capacitive loading, operating frequency, series resistance, FPGA output drive strength, slew rate, and receiver sampling timing on digital interface reliability.

A programmable digital transmitter and synchronized receiver were implemented in Verilog on a Digilent Zybo Z7-20 FPGA development board. Hardware performance was evaluated using oscilloscope measurements and Vivado Integrated Logic Analyzer (ILA) captures.

## Key Results

- Tested four discrete frequencies from 100 kHz to 10.417 MHz; all unloaded tests passed, while the 470 pF load caused errors at the two highest frequencies.
- Conducted eight quantitative digital validation tests covering approximately 336 million samples.
- Observed zero detected errors across approximately 165 million samples without external capacitive loading.
- Identified approximately 50% sample error rates at higher frequencies under capacitive loading.
- Improved receiver sampling timing by allowing an additional 16 ns of signal settling time at 10.417 MHz.
- Completed schematic capture and electrical rules checking in KiCad.

## Hardware and Software

| Component | Specification |
|---|---|
| FPGA development board | Digilent Zybo Z7-20 |
| FPGA | Xilinx Zynq-7020 |
| System clock | 125 MHz |
| I/O standard | LVCMOS33 |
| Series resistance | 100 Ω / 1 kΩ |
| Capacitive load | 470 pF / Not installed |
| Output drive settings | 4 mA / 8 mA |
| Slew rate | SLOW / FAST |
| Oscilloscope | FNIRSI 2C53T |
| Hardware description language | Verilog |
| FPGA development software | Vivado 2017.4 |
| Schematic capture | KiCad |

## System Architecture

```text
              125 MHz System Clock
                        |
                Frequency Divider
                        |
                FPGA Transmitter
                        |
 JE1 / TX ---- R1 ------+------ JE2 / RX
      |                 |           |
     CH1               CH2    RX Synchronizer
                        |           |
                       C1     Sample Comparison
                        |           |
                       GND    Validation Counters
                                    |
                              LEDs and ILA
```

The external capacitor is optional, allowing direct comparison between capacitively loaded and unloaded configurations.

## Operating Frequencies

| SW1 | SW0 | Half-period clock cycles | Frequency |
|---|---|---:|---:|
| 0 | 0 | 625 | 100 kHz |
| 0 | 1 | 63 | 992.06 kHz |
| 1 | 0 | 13 | 4.808 MHz |
| 1 | 1 | 6 | 10.417 MHz |

The output frequency is determined by:

$$
f_{TX}=\frac{f_{CLK}}{2N}
$$

## Experimental Methodology

1. Implemented a programmable FPGA square-wave transmitter.
2. Established baseline oscilloscope measurements.
3. Introduced resistive and capacitive loading.
4. Evaluated waveform attenuation across four frequencies.
5. Investigated output drive strength and slew rate settings.
6. Implemented synchronized digital reception and error counting.
7. Optimized the receiver sampling point.
8. Conducted regression testing with and without capacitive loading.
9. Captured quantitative validation results using Vivado ILA.
10. Documented the circuit in KiCad.

## Circuit Analysis

The external resistor and capacitor form a first-order RC low-pass network.

$$
\tau=RC
$$

$$
f_c=\frac{1}{2\pi RC}
$$

$$
t_r\approx2.2RC
$$

| Resistance | Capacitance | Time constant | Cutoff frequency |
|---|---:|---:|---:|
| 1 kΩ | 470 pF | 470 ns | 338.6 kHz |
| 100 Ω | 470 pF | 47 ns | 3.386 MHz |

Component tolerance analysis was performed using ±5% resistance and ±10% capacitance tolerances.

## Oscilloscope Measurements

Final configuration: 100 Ω series resistor, 8 mA DRIVE setting, FAST slew rate.

| Frequency | Unloaded RX Vpp | Loaded RX Vpp |
|---|---:|---:|
| 100 kHz | 3.66 V | 3.66 V |
| 992.06 kHz | 3.66 V | 3.18 V |
| 4.808 MHz | 3.38 V | 1.12 V |
| 10.417 MHz | 2.57 V | 0.574 V |

> **Measurement provenance (Rev. 1.1):** The CH2 Vpp values in the final test table are taken from the eight archived oscilloscope BMP captures. The original report also contains measurements from other characterization settings; see Appendix B in `documentation/FPGA_Validation_Report_Rev1_1.pdf` for reconciliation.


These values were extracted from the archived oscilloscope screenshots. Earlier measurements showed some variation.

[Oscilloscope captures](measurements/oscilloscope/)

## Quantitative Digital Validation

Sample error rate is calculated as:

$$
SER=\frac{N_{errors}}{N_{samples}}\times100\%
$$

### With 470 pF Capacitive Load

| Frequency | Samples | Errors | SER |
|---|---:|---:|---:|
| 100 kHz | 1,223,683 | 0 | 0% |
| 992.06 kHz | 11,008,207 | 0 | 0% |
| 4.808 MHz | 49,731,512 | 24,865,754 | 50% |
| 10.417 MHz | 109,158,983 | 54,579,492 | 50% |

### Without External Capacitive Load

| Frequency | Samples | Errors | SER |
|---|---:|---:|---:|
| 100 kHz | 1,069,843 | 0 | 0% |
| 992.06 kHz | 10,369,680 | 0 | 0% |
| 4.808 MHz | 48,349,447 | 0 | 0% |
| 10.417 MHz | 105,306,908 | 0 | 0% |

[Integrated Logic Analyzer captures](measurements/ILA/)

## Failure Investigation and Corrective Actions

Increasing the operating frequency while maintaining the external capacitive load resulted in significant attenuation of the received signal.

ILA captures indicated that the receiver remained predominantly HIGH under severe loading conditions, producing approximately 50% incorrect samples for the alternating test pattern.

Corrective actions investigated included:

- Reducing series resistance from 1 kΩ to 100 Ω.
- Increasing the FPGA output DRIVE setting.
- Changing the output slew rate from SLOW to FAST.
- Moving the receiver sampling point later in the signal period.
- Removing the external capacitive load to establish an unloaded reference.

The final unloaded configuration demonstrated zero detected errors at all four tested frequencies.

## FPGA Status Indicators

| LED | Function |
|---|---|
| LD0 | Sample comparisons active |
| LD1 | Error detected |
| LD2 | Samples collected with no detected errors |
| LD3 | Sample counter activity indicator |

BTN0 resets the validation logic and counters.

## Reproduction Instructions

1. Create a Vivado RTL project targeting the Zybo Z7-20.
2. Import the Verilog source from the rtl directory.
3. Import the XDC constraints.
4. Generate the FPGA bitstream.
5. Connect the external RC circuit according to the KiCad schematic.
6. Program the FPGA.
7. Select an operating frequency using SW0 and SW1.
8. Press and release BTN0.
9. Observe the LED status indicators.
10. Insert ILA probes for quantitative analysis of the validation counters and receiver signals.

## Repository Structure

```text
FPGA-Signal-Integrity-Validation/
├── rtl/
├── constraints/
├── schematic/
├── documentation/
├── measurements/
│   ├── oscilloscope/
│   └── ILA/
├── LICENSE
└── README.md
```

## Engineering Documentation

- [Engineering validation report](documentation/)
- [KiCad schematic](schematic/)
- [Verilog source code](rtl/)
- [FPGA constraints](constraints/)
- [Experimental measurements](measurements/)
- [Vivado implementation timing evidence](evidence/timing/)


## Implemented FPGA Timing (Vivado 2017.4)

The archived reports were generated on 9 December 2026 from the implemented `signal_validator` design targeting the Zynq-7020 (`7z020-clg400`, speed grade -1).

| Check | Implemented result |
|---|---:|
| System clock period | 8.000 ns (125 MHz) |
| Worst setup slack (WNS) | +2.097 ns |
| Total setup negative slack (TNS) | 0.000 ns |
| Worst hold slack (WHS) | +0.043 ns |
| Total hold negative slack (THS) | 0.000 ns |
| Failing setup/hold endpoints | 0 / 0 |

Vivado reports that all user-specified timing constraints are met. The separate JTAG debug clock is 30.303 MHz; the debug hub configuration property does **not** imply a 300 MHz system clock. The timing check also flags **four input ports and five output ports without I/O delay constraints**, so this is evidence of constrained internal implementation timing, **not** a complete external interface timing-margin analysis.

Raw reports: [`clocks.rpt`](evidence/timing/clocks.rpt) and [`timing_summary.rpt`](evidence/timing/timing_summary.rpt).

## Experimental Limitations

Testing was conducted on a room-temperature breadboard setup using a repetitive alternating digital pattern.

Results do not constitute automotive environmental qualification or guarantee error-free operation under arbitrary data patterns, supply variations, temperature extremes, or electromagnetic interference.

The component tolerance analysis addresses passive component tolerances rather than comprehensive automotive worst-case circuit analysis.

## Skills Demonstrated

- Digital hardware design
- FPGA and RTL development
- Signal integrity characterization
- Analog circuit analysis
- Component tolerance analysis
- Schematic capture
- Oscilloscope-based hardware debugging
- Integrated logic analysis
- Component-level validation
- Hardware failure investigation
- Technical engineering documentation

## License

This project is released under the MIT License.
