# Project P4: 8-Tap FIR Filter in Verilog (FPGA / Fixed-Point Q1.15)

Hardware implementation of an 8-tap low-pass FIR filter in Verilog with fixed-point Q1.15 arithmetic, simulated using Icarus Verilog on EDA Playground.

## Architecture
- 8-stage tapped delay line (shift register)
- Parallel multipliers (16x16 signed -> 32-bit)
- 40-bit accumulator with saturation logic
- Q1.15 coefficients: [1,2,3,4,4,3,2,1]/20

## Results
- Impulse response: 1637, 3276, 4914, 6553, 6553, 4914, 3276, 1637 (matches ideal with 1-LSB truncation)
- 5 MHz sine wave @ 100 MHz sampling verified
- Simulated with Icarus Verilog 12.0 on EDA Playground

## Files
- `src/fir_filter.v` — Synthesizable FIR filter RTL
- `tb/tb_fir_filter.v` — Testbench (impulse + sine)
- `results/sim_log.txt` — Full simulation log
- `results/waveform_impulse.png` — EPWave impulse response screenshot