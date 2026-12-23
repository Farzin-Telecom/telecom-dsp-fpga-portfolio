# Project P1: OFDM-QPSK Link Simulation over AWGN (MATLAB)

Complete baseband OFDM link simulation in MATLAB:
- QPSK modulation/demodulation (unit energy)
- Unitary IFFT/FFT OFDM modulation with Cyclic Prefix (CP)
- AWGN channel and BER vs. Es/N0 analysis
- Received constellation diagram at 20 dB

## Parameters
- N_fft = 64
- N_cp = 16
- N_sym = 2000
- Modulation: QPSK

## Results
- Simulated BER matches theoretical QPSK curve in AWGN from 0 to 12 dB
- Clean 4-cluster QPSK constellation at 20 dB

## Files
- `ofdm_ber.m` — main simulation script
- `ber_awgn.png` — BER vs. Es/N0 plot
- `constellation.png` — received QPSK constellation

## How to run
Open `ofdm_ber.m` in MATLAB R2022a and press Run.