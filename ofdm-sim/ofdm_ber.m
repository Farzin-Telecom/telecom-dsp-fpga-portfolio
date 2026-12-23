% ofdm_ber.m - OFDM-QPSK link simulation over AWGN (final fixed)
clear; clc; close all;
rng(42);

N_fft = 64;
N_cp  = 16;
N_sym = 2000;
N_bits = N_sym * N_fft * 2;

SNR_dB_list = 0:2:20;
BER_sim = zeros(size(SNR_dB_list));

for idx = 1:length(SNR_dB_list)
    SNR_dB = SNR_dB_list(idx);

    % --- Bits -> QPSK (unit energy) ---
    bits = randi([0 1], N_bits, 1);
    bits_mat = reshape(bits, 2, []).';
    symbols = (1 - 2*bits_mat(:,1)) + 1i*(1 - 2*bits_mat(:,2));
    symbols = symbols / sqrt(2);

    % --- OFDM modulation ---
    S = reshape(symbols, N_fft, N_sym).';      % N_sym x N_fft
    s_t = ifft(S, N_fft, 2) * sqrt(N_fft);     % unitary IFFT
    s_cp = [s_t(:, end-N_cp+1:end), s_t];      % CP
    tx = reshape(s_cp.', [], 1);               % serialize row-wise

    % --- AWGN ---
    SNR_lin = 10^(SNR_dB/10);
    N0 = 1 / SNR_lin;
    noise = sqrt(N0/2) * (randn(size(tx)) + 1i*randn(size(tx)));
    rx = tx + noise;

    % --- OFDM demodulation ---
    rx_mat = reshape(rx, N_fft + N_cp, N_sym).';
    rx_mat = rx_mat(:, N_cp+1:end);            % remove CP
    S_hat = fft(rx_mat, N_fft, 2) / sqrt(N_fft); % unitary FFT
    symbols_hat = reshape(S_hat.', [], 1);     % <-- FIX: serialize row-wise

    % --- QPSK demod ---
    bits_hat = zeros(N_bits, 1);
    bits_hat(1:2:end) = real(symbols_hat) < 0;
    bits_hat(2:2:end) = imag(symbols_hat) < 0;

    BER_sim(idx) = mean(bits ~= bits_hat);
    fprintf('SNR = %2d dB   BER = %.4e\n', SNR_dB, BER_sim(idx));
end

% --- Theory ---
SNR_lin = 10.^(SNR_dB_list/10);
BER_theory = 0.5 * erfc(sqrt(SNR_lin/2));

% --- Plot BER ---
figure;
semilogy(SNR_dB_list, BER_sim, 'o-', 'LineWidth', 1.5); hold on;
semilogy(SNR_dB_list, BER_theory, '--', 'LineWidth', 1.5);
xlabel('E_s/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('OFDM-QPSK BER over AWGN  (N_{fft}=64, CP=16)');
grid on;
ylim([1e-6 1]);
legend('OFDM-QPSK (sim)', 'QPSK theory (AWGN)', 'Location', 'southwest');
saveas(gcf, 'ber_awgn.png');

% --- Constellation @ 20 dB ---
SNR_dB = 20;
bits = randi([0 1], N_bits, 1);
bits_mat = reshape(bits, 2, []).';
symbols = (1 - 2*bits_mat(:,1)) + 1i*(1 - 2*bits_mat(:,2));
symbols = symbols / sqrt(2);
S = reshape(symbols, N_fft, N_sym).';
s_t = ifft(S, N_fft, 2) * sqrt(N_fft);
s_cp = [s_t(:, end-N_cp+1:end), s_t];
tx = reshape(s_cp.', [], 1);
SNR_lin = 10^(SNR_dB/10);
noise = sqrt(1/(2*SNR_lin)) * (randn(size(tx)) + 1i*randn(size(tx)));
rx = tx + noise;
rx_mat = reshape(rx, N_fft + N_cp, N_sym).';
rx_mat = rx_mat(:, N_cp+1:end);
S_hat = fft(rx_mat, N_fft, 2) / sqrt(N_fft);
symbols_hat = reshape(S_hat.', [], 1);         % <-- FIX here too

figure;
plot(real(symbols_hat), imag(symbols_hat), '.', 'MarkerSize', 2);
xlabel('In-phase'); ylabel('Quadrature');
title('QPSK constellation after OFDM @ 20 dB');
grid on; axis equal;
xlim([-1.5 1.5]); ylim([-1.5 1.5]);
saveas(gcf, 'constellation.png');

fprintf('Saved: ber_awgn.png and constellation.png\n');