# Project P3: Multi-User OFDMA and PAPR Analysis (MATLAB)

## Part A: 2-User OFDMA
- Interleaved subcarrier allocation (odd/even)
- Independent 4-tap Rayleigh channels per user
- Zero-forcing equalization with ideal CSI
- BER curves for both users are symmetric and match
- BER at 18 dB: ~7.5e-3 for both users

## Part B: PAPR CCDF and SLM Reduction
- PAPR CCDF for N = 64, 256, 1024 (4x oversampling, QPSK)
- Mean PAPR increases with N: 7.39 / 8.39 / 9.22 dB
- Selective Mapping (SLM, U=4) shifts CCDF left by ~2.5-3 dB for N=64

## Files
- `ofdma_papr.m` — main script
- `ber_ofdma.png` — 2-user OFDMA BER
- `papr_ccdf.png` — PAPR CCDF + SLM comparison