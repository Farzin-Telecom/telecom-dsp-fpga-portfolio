% ofdma_papr.m - Project P3 (fixed SLM)
clear; clc; close all;
rng(42);

%% PART A: 2-USER OFDMA (Interleaved subcarrier allocation)
N_fft = 64; N_cp = 16; N_sym = 400;
user_idx{1} = 1:2:N_fft;
user_idx{2} = 2:2:N_fft;
N_sc = N_fft / 2;
N_bits_user = N_sym * N_sc * 2;

pdp = [0.6 0.25 0.1 0.05]; L = length(pdp);
SNR_dB_list = 0:3:18;
BER_user1 = zeros(size(SNR_dB_list));
BER_user2 = zeros(size(SNR_dB_list));

for s_idx = 1:length(SNR_dB_list)
    SNR_dB = SNR_dB_list(s_idx);
    SNR_lin = 10^(SNR_dB/10);
    N0 = 1 / SNR_lin;

    bits1 = randi([0 1], N_bits_user, 1);
    bm1 = reshape(bits1, 2, []).';
    sym1 = reshape(((1-2*bm1(:,1)) + 1j*(1-2*bm1(:,2))) / sqrt(2), N_sc, N_sym);

    bits2 = randi([0 1], N_bits_user, 1);
    bm2 = reshape(bits2, 2, []).';
    sym2 = reshape(((1-2*bm2(:,1)) + 1j*(1-2*bm2(:,2))) / sqrt(2), N_sc, N_sym);

    err1 = 0; err2 = 0;

    for m = 1:N_sym
        X_freq = zeros(N_fft, 1);
        X_freq(user_idx{1}) = sym1(:, m);
        X_freq(user_idx{2}) = sym2(:, m);

        s_t = ifft(X_freq, N_fft) * sqrt(N_fft);
        s_cp = [s_t(end-N_cp+1:end); s_t];

        h1 = sqrt(pdp(:)/2) .* (randn(L,1) + 1j*randn(L,1));
        h2 = sqrt(pdp(:)/2) .* (randn(L,1) + 1j*randn(L,1));
        H1 = fft(h1, N_fft);
        H2 = fft(h2, N_fft);

        Y_freq = zeros(N_fft, 1);
        Y_freq(user_idx{1}) = X_freq(user_idx{1}) .* H1(user_idx{1});
        Y_freq(user_idx{2}) = X_freq(user_idx{2}) .* H2(user_idx{2});

        noise_f = sqrt(N0/2) * (randn(N_fft,1) + 1j*randn(N_fft,1));
        Y_freq_noisy = Y_freq + noise_f;

        S_hat1 = Y_freq_noisy(user_idx{1}) ./ H1(user_idx{1});
        S_hat2 = Y_freq_noisy(user_idx{2}) ./ H2(user_idx{2});

        idx_b1 = ((m-1)*N_sc*2 + 1) : (m*N_sc*2);
        b1_hat = qpsk_demod_local(S_hat1);
        b2_hat = qpsk_demod_local(S_hat2);

        err1 = err1 + sum(bits1(idx_b1) ~= b1_hat);
        err2 = err2 + sum(bits2(idx_b1) ~= b2_hat);
    end

    BER_user1(s_idx) = err1 / N_bits_user;
    BER_user2(s_idx) = err2 / N_bits_user;
    fprintf('OFDMA SNR=%2d dB | User1 BER=%.3e | User2 BER=%.3e\n', ...
        SNR_dB, BER_user1(s_idx), BER_user2(s_idx));
end

figure;
semilogy(SNR_dB_list, BER_user1, 'b-o', 'LineWidth', 1.5); hold on;
semilogy(SNR_dB_list, BER_user2, 'r-s', 'LineWidth', 1.5);
xlabel('E_s/N_0 (dB)'); ylabel('BER');
title('2-User OFDMA over Independent Multipath Rayleigh Channels');
grid on; ylim([1e-5 1]);
legend('User 1 (odd subcarriers)', 'User 2 (even subcarriers)', 'Location', 'southwest');
saveas(gcf, 'ber_ofdma.png');

%% PART B: PAPR CCDF + SLM
N_list = [64, 256, 1024];
osr = 4;
N_sym_papr = 5000;
PAPR_dB_grid = 0:0.5:12;

figure;
colors = {'b', 'r', 'k'};
for n_idx = 1:length(N_list)
    N = N_list(n_idx);
    papr_all = zeros(N_sym_papr, 1);
    for m = 1:N_sym_papr
        bits = randi([0 1], N*2, 1);
        bm = reshape(bits, 2, []).';
        X = ((1-2*bm(:,1)) + 1j*(1-2*bm(:,2))) / sqrt(2);
        s = ifft([X; zeros((osr-1)*N, 1)], osr*N) * sqrt(osr*N);
        p_inst = abs(s).^2;
        papr_all(m) = 10*log10(max(p_inst) / mean(p_inst));
    end
    ccdf = zeros(size(PAPR_dB_grid));
    for p = 1:length(PAPR_dB_grid)
        ccdf(p) = mean(papr_all > PAPR_dB_grid(p));
    end
    semilogy(PAPR_dB_grid, ccdf, [colors{n_idx} '-'], 'LineWidth', 1.5);
    hold on;
    fprintf('PAPR CCDF computed for N=%d (mean PAPR=%.2f dB)\n', N, mean(papr_all));
end

% SLM for N=64, U=4
N = 64; U = 4; N_sym_slm = 2000;
papr_slm = zeros(N_sym_slm, 1);
phase_vecs = exp(1j * 2*pi * rand(U, N));
for m = 1:N_sym_slm
    bits = randi([0 1], N*2, 1);
    bm = reshape(bits, 2, []).';
    X = ((1-2*bm(:,1)) + 1j*(1-2*bm(:,2))) / sqrt(2);   % N x 1
    min_papr = inf;
    for u = 1:U
        Xu = X .* phase_vecs(u,:).';                    % <-- FIX: N x 1 (بدون .' بیرونی)
        s = ifft([Xu; zeros((osr-1)*N, 1)], osr*N) * sqrt(osr*N);
        p_inst = abs(s).^2;
        p = 10*log10(max(p_inst) / mean(p_inst));
        if p < min_papr, min_papr = p; end
    end
    papr_slm(m) = min_papr;
end
ccdf_slm = zeros(size(PAPR_dB_grid));
for p = 1:length(PAPR_dB_grid)
    ccdf_slm(p) = mean(papr_slm > PAPR_dB_grid(p));
end
semilogy(PAPR_dB_grid, ccdf_slm, 'm--o', 'LineWidth', 1.5);

xlabel('PAPR_0 (dB)'); ylabel('Pr(PAPR > PAPR_0)');
title('PAPR CCDF of OFDM (QPSK) + SLM (N=64, U=4)');
grid on; ylim([1e-4 1]);
legend('N=64', 'N=256', 'N=1024', 'N=64 SLM (U=4)', 'Location', 'southwest');
saveas(gcf, 'papr_ccdf.png');
fprintf('Saved: ber_ofdma.png and papr_ccdf.png\n');

function bits = qpsk_demod_local(S)
    b0 = real(S) < 0;
    b1 = imag(S) < 0;
    bits = reshape([b0.'; b1.'], [], 1);
end