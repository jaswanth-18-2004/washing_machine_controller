# Washing Machine Controller (SystemVerilog)

## Overview
This project implements a washing machine controller in SystemVerilog using a finite state machine. The controller takes the machine through soak, wash, drain, rinse and spin, and signals when the cycle is complete.

The user can select quick, normal or heavy mode, which changes the wash and rinse durations. For safety, opening the door pauses the cycle and switches off all process outputs, and closing it resumes from the same point. The design is verified with directed and random tests that check the outputs on every clock cycle.

## State Diagram
![Diagram](picture/state_diagram.png)
Each state advances when its timer ends. Opening the door freezes the state and timer and switches off the process outputs.

## Durations (clock cycles)
| Mode | SOAK | WASH | DRAIN | RINSE | SPIN |
|---|---|---|---|---|---|
| 0 Quick | 5 | 4 | 3 | 3 | 4 |
| 1 Normal | 5 | 7 | 3 | 6 | 4 |
| 2 Heavy | 5 | 10 | 3 | 8 | 4 |

## Signals
- Inputs: `clk`, `reset`, `start`, `door_closed`, `mode[1:0]`
- Outputs: `fill_water`, `wash`, `drain`, `rinse`, `spin`, `done`

## Verification
Directed tests (each mode, door opened mid-wash) and 5,000 cycles of random stimulus with automatic output checking. Result: TEST PASSED, zero mismatches.

## Waveform
![Waveform](waveforms/waveform.png)

Quick, normal and start of heavy mode.

## Project Structure
```
rtl/washing_machine_v2.sv
tb/tb_v2.sv
picture/
waveforms/
documentation/
README.md
```

## Tools
AMD Vivado (XSim). Set `tb_v2` as simulation top.

## Future Improvements
- Drain state after rinse
- Door input synchronizer and debounce
- Assertions and functional coverage
