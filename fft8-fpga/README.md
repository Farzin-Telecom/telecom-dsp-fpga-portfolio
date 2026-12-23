# Project P5: 8-Point Radix-2 DIF FFT in Verilog (Fixed-Point Q1.15)

Hardware implementation of an 8-point Decimation-In-Frequency (DIF) FFT in Verilog with fixed-point Q1.15 arithmetic, simulated using Icarus Verilog on EDA Playground.

## Architecture
- 3-stage pipelined Radix-2 DIF butterfly network
- 16-bit Q1.15 complex inputs/outputs, 32-bit internal datapath
- Twiddle factor W8^1 = 23170 - j*23170 (Q1.15), W8^2 = -j
- Bit-reversal output mapping to natural order X[0]..X[7]
- 1/8 scaling (>>> 3) to prevent overflow and normalize dynamic range
- Valid flag asserted after pipeline latency

## Test & Results
Input stimulus: complex exponential tone at frequency bin k=2:
x[n] = 16384 * exp(+j*2*pi*2*n/8)

Simulation output (normalized by 1/8):
- X[2] = 16384 + j(0)   (peak at correct bin)
- X[0], X[1], X[3], X[4], X[5], X[6], X[7] = 0 + j(0)
- Verified with Icarus Verilog 12.0 (-Wall, -g2012), zero warnings

## Files
- `src/fft8_dif.v` — Synthesizable 8-point DIF FFT RTL
- `tb/tb_fft8_dif.v` — Testbench with complex exponential stimulus
- `results/sim_log.txt` — Full simulation log
- `results/waveform.png` — EPWave waveform screenshot at 65 ns

## How to run
Option A: Paste `src/fft8_dif.v` and `tb/tb_fft8_dif.v` into EDA Playground (Icarus Verilog 12.0).

Option B (command line with Icarus Verilog):
```bash
iverilog -Wall -g2012 -o fft_sim src/fft8_dif.v tb/tb_fft8_dif.v
vvp fft_sim