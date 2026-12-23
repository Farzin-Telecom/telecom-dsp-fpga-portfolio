% ofdm_multipath_ber.m - OFDM-QPSK over Multipath Rayleigh channel
% Channel estimation: LS + interpolation vs LMMSE vs Ideal CSI
clear; clc; close all;
rng(42);

%% Parameters
N_fft  = 64;
N_cp   = 16;
N_sym  = 500;
pilot_idx = 1:4:N_fft;                    % 16 pilots (comb-type)
data_idx  = setdiff(1:N_fft, pilot_idx);  % 48 data subcarriers
N_data = length(data_idx);
N_bits = N_sym * N_data * 2;

% Channel: 4-tap Rayleigh with PDP = [0.6 0.25 0.1 0.05], delays = 0..3
pdp    = [0.6, 0.25, 0.1, 0.05];
L      = length(pdp);
delays = 0:L-1;

% Known QPSK pilot symbols (unit energy)
pilot_sym = (1/sqrt(2)) * (ones(length(pilot_idx),1) + 1j*ones(length(pilot_idx),1));

% Frequency-domain channel covariance matrix R_HH (N_fft x N_fft)
k = (1:N_fft).';
R_HH = zeros(N_fft, N_fft);
for l = 1:L
    R_HH = R_HH + pdp(l) * exp(-1j * 2*pi * (k - k.') * delays(l) / N_fft);
end
R_pp    = R_HH(pilot_idx, pilot_idx);     % P x P
R_all_p = R_HH(:, pilot_idx);             % N_fft x P

%% SNR loop
SNR_dB_list = 0:3:21;
BER_ideal = zeros(size(SNR_dB_list));
BER_LS    = zeros(size(SNR_dB_list));
BER_MMSE  = zeros(size(SNR_dB_list));
BER_noeq  = zeros(size(SNR_dB_list));

for s_idx = 1:length(SNR_dB_list)
    SNR_dB  = SNR_dB_list(s_idx);
    SNR_lin = 10^(SNR_dB/10);
    N0      = 1 / SNR_lin;

    % Precompute LMMSE Wiener filter matrix for this SNR
    W_MMSE = R_all_p / (R_pp + N0 * eye(length(pilot_idx)));

    % Generate data bits and symbols
    bits = randi([0 1], N_bits, 1);
    bits_mat = reshape(bits, 2, []).';
    data_sym = ((1 - 2*bits_mat(:,1)) + 1j*(1 - 2*bits_mat(:,2))) / sqrt(2);
    data_sym = reshape(data_sym, N_data, N_sym);   % N_data x N_sym

    err_ideal = 0; err_LS = 0; err_MMSE = 0; err_noeq = 0;

    for m = 1:N_sym
        % --- Build frequency-domain symbol ---
        X_freq = zeros(N_fft, 1);
        X_freq(pilot_idx) = pilot_sym;
        X_freq(data_idx)  = data_sym(:, m);

        % --- OFDM modulate (unitary IFFT + CP) ---
        s_t  = ifft(X_freq, N_fft) * sqrt(N_fft);
        s_cp = [s_t(end-N_cp+1:end); s_t];

        % --- Draw random multipath Rayleigh channel ---
        h = sqrt(pdp(:)/2) .* (randn(L,1) + 1j*randn(L,1));

        % --- Linear convolution (multipath) + AWGN ---
        rx_clean = conv(s_cp, h);
        noise = sqrt(N0/2) * (randn(size(rx_clean)) + 1j*randn(size(rx_clean)));
        rx = rx_clean + noise;

        % --- Remove CP and demodulate (unitary FFT) ---
        rx_use = rx(N_cp+1 : N_cp+N_fft);
        Y_freq = fft(rx_use, N_fft) / sqrt(N_fft);

        % --- True channel frequency response (Ideal CSI) ---
        H_true = fft(h, N_fft);

        % --- Channel estimation at pilots ---
        H_LS_p = Y_freq(pilot_idx) .* conj(pilot_sym);

        % LS + linear interpolation
        H_LS_all = interp1(pilot_idx, H_LS_p, (1:N_fft).', 'linear', 'extrap');

        % LMMSE (Wiener filter)
        H_MMSE_all = W_MMSE * H_LS_p;

        % --- Zero-Forcing equalization on data subcarriers ---
        S_ideal = Y_freq(data_idx) ./ H_true(data_idx);
        S_LS    = Y_freq(data_idx) ./ H_LS_all(data_idx);
        S_MMSE  = Y_freq(data_idx) ./ H_MMSE_all(data_idx);
        S_noeq  = Y_freq(data_idx);

        % --- QPSK demodulation ---
        idx_b  = ((m-1)*N_data*2 + 1) : (m*N_data*2);
        bits_m = bits(idx_b);

        b_ideal = qpsk_demod_vec(S_ideal);
        b_LS    = qpsk_demod_vec(S_LS);
        b_MMSE  = qpsk_demod_vec(S_MMSE);
        b_noeq  = qpsk_demod_vec(S_noeq);

        err_ideal = err_ideal + sum(bits_m ~= b_ideal);
        err_LS    = err_LS    + sum(bits_m ~= b_LS);
        err_MMSE  = err_MMSE  + sum(bits_m ~= b_MMSE);
        err_noeq  = err_noeq  + sum(bits_m ~= b_noeq);
    end

    BER_ideal(s_idx) = err_ideal / N_bits;
    BER_LS(s_idx)    = err_LS    / N_bits;
    BER_MMSE(s_idx)  = err_MMSE  / N_bits;
    BER_noeq(s_idx)  = err_noeq  / N_bits;

    fprintf('SNR=%2d dB | Ideal=%.3e | MMSE=%.3e | LS=%.3e | NoEq=%.3e\n', ...
        SNR_dB, BER_ideal(s_idx), BER_MMSE(s_idx), BER_LS(s_idx), BER_noeq(s_idx));
end

%% Plot BER
figure;
semilogy(SNR_dB_list, BER_ideal, 'k-o', 'LineWidth', 1.5); hold on;
semilogy(SNR_dB_list, BER_MMSE,  'b-s', 'LineWidth', 1.5);
semilogy(SNR_dB_list, BER_LS,    'r-^', 'LineWidth', 1.5);
semilogy(SNR_dB_list, BER_noeq,  'g--', 'LineWidth', 1.2);
xlabel('E_s/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('OFDM-QPSK over 4-tap Multipath Rayleigh: Channel Estimation');
grid on;
ylim([1e-5 1]);
legend('Ideal CSI', 'LMMSE', 'LS + Interp', 'No Equalization', 'Location', 'southwest');
saveas(gcf, 'ber_multipath.png');

%% Local function for QPSK demapping
function bits = qpsk_demod_vec(S)
    b0 = real(S) < 0;
    b1 = imag(S) < 0;
    bits = reshape([b0.'; b1.'], [], 1);
end