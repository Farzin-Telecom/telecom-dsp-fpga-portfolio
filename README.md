# Telecom DSP & FPGA Portfolio (MATLAB / Verilog)

Collection of baseband communication, DSP, and FPGA/HDL projects focused on OFDM, OFDMA, channel estimation, FIR filtering, and FFT implementation.

## Projects

### P1 — OFDM-QPSK over AWGN (`ofdm-sim/`)
- MATLAB baseband OFDM link simulation with unitary IFFT/FFT and cyclic prefix (CP)
- BER matches theoretical QPSK in AWGN
- ![BER](ofdm-sim/ber_awgn.png)
- ![Constellation](ofdm-sim/constellation.png)

### P2 — OFDM over Multipath Rayleigh + Channel Estimation (`ofdm-multipath/`)
- 4-tap Rayleigh channel, comb-type pilots
- LS + linear interpolation vs LMMSE (Wiener) vs Ideal CSI vs No Equalization
- ![Multipath BER](ofdm-multipath/ber_multipath.png)

### P3 — 2-User OFDMA + PAPR / SLM (`ofdma-papr/`)
- Interleaved subcarrier allocation for 2 users with independent Rayleigh channels
- PAPR CCDF analysis (N=64, 256, 1024) and Selective Mapping (SLM, U=4)
- ![OFDMA BER](ofdma-papr/ber_ofdma.png)
- ![PAPR CCDF](ofdma-papr/papr_ccdf.png)

### P4 — 8-Tap FIR Filter in Verilog (`fir-fpga/`)
- Fixed-point Q1.15 pipelined FIR filter with saturation
- Testbench: impulse response + 5 MHz sine wave
- ![FIR Waveform](fir-fpga/results/waveform_impulse.png)

### P5 — 8-Point Radix-2 DIF FFT in Verilog (`fft8-fpga/`)
- 3-stage pipelined DIF FFT, Q1.15, bit-reversal natural-order output
- Complex exponential tone at bin k=2 verified: X[2] = 16384
- ![FFT Waveform](fft8-fpga/results/waveform.png)

## Tools & Skills
- **Languages:** MATLAB, Verilog/SystemVerilog, Fixed-Point (Q1.15)
- **Domains:** OFDM/OFDMA, Channel Estimation (LS/LMMSE), PAPR/SLM, FIR, FFT
- **Simulation:** MATLAB R2022a, Icarus Verilog 12.0 (EDA Playground)