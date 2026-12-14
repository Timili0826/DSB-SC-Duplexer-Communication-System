# DSB-SC Full-Duplex Audio Communication System

ESE 342 (Communication Systems) Design Project 1: a DSB-SC full-duplex voice radio for
point-to-point communication between Station A (SBU West Campus) and Station B (SBU East
Campus), built around the Analog Devices AD9363 RF agile transceiver
(FDD, 906 MHz TX / 924 MHz RX, 50 kHz low-IF, ~1 km link).

## Repository layout

| Folder | Contents |
| --- | --- |
| `design/block-diagram/` | Station A hardware block diagram (Station B is identical, TX/RX LOs swapped) |
| `design/bom/` | Appendix 8b: Bill of Materials and Zynq-7010 resource check |
| `design/analysis/` | Hardware-to-simulation mapping and Case 1–4 analysis |
| `simulation/matlab/` | `Script342.m` (Section 5c verification script) and the Simulink model `FinalPrj.slx` |
| `simulation/figures/` | Exported simulation figures used in the report |
| `report/` | Final project report PDF; LaTeX source in `report/latex/` (`main.tex` + `figures/`, builds with `latexmk -pdf main.tex` or on Overleaf) |

## Running the simulation

1. Open MATLAB in `simulation/matlab/` (requires Simulink and the Signal Processing Toolbox).
2. Run `Script342.m`. It runs `FinalPrj.slx` for the four cases (locked baseline,
   squaring-loop imperfection, 60° static phase error, 2.4 Hz frequency offset), prints the
   SNR/NMSE summary and draws Figures 5c-1 to 5c-3.

Simulink cache files (`slprj/`, `*.slxc`) are build artifacts and are not tracked.
