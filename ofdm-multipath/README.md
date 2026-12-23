# Project P2: OFDM-QPSK over Multipath Rayleigh Channel (MATLAB)

Simulation of OFDM-QPSK link over a 4-tap multipath Rayleigh channel with channel estimation and zero-forcing equalization.

## System Parameters
- N_fft = 64, N_cp = 16, N_sym = 500
- Modulation: QPSK
- Channel: 4-tap Rayleigh, PDP = [0.6 0.25 0.1 0.05], delays = [0 1 2 3]
- Pilots: Comb-type, every 4th subcarrier (16 pilots, 48 data)

## Channel Estimation Methods
1. **Ideal CSI** (perfect channel knowledge, reference)
2. **LS + Linear Interpolation** across subcarriers
3. **LMMSE (Wiener Filter)** using frequency-domain covariance matrix
4. **No Equalization** (baseline)

## Results
- LMMSE approaches Ideal CSI within < 1 dB at moderate/high SNR
- LS + linear interpolation suffers ~2-3 dB penalty due to noise enhancement
- No equalization yields BER ~ 0.5 (channel destroys constellation)
- Ideal CSI follows theoretical Rayleigh fading ZF limit (~4e-3 at 21 dB)

## Files
- `ofdm_multipath_ber.m` — main simulation script
- `ber_multipath.png` — BER vs Es/N0 for all methods

## How to run
Open `ofdm_multipath_ber.m` in MATLAB R2022a and press Run.