%% P2_zf_precoder_vs_receiver.m
% Author : PARK, SEHO
% Task   : Homework 3 - Problem 2
%
% Objective
%   Spatial multiplexing with 4 x 4 and 8 x 8 antennas (4 or 8 QPSK streams).
%   Implement the zero-forcing precoder (transmitter inverts H) and the
%   zero-forcing receiver (receiver inverts H), measure the BER and explain
%   the difference.
%
% Theoretical background
%   - ZF receiver: s_hat = (H^H H)^-1 H^H y = s + (H^H H)^-1 H^H n
%       stream k SNR = rho / [(H^H H)^-1]_kk  ~ rho * Exp(1) for N x N
%       -> each stream behaves like SISO Rayleigh (diversity 1) for any N.
%   - ZF precoder: x = beta H^-1 s, beta = sqrt(N / ||H^-1||_F^2) keeps the
%     total transmit power equal to N. y = H x + n = beta s + n.
%       every stream SNR = rho beta^2 = rho N / sum_k [(H^H H)^-1]_kk
%     The power scaling beta is set by ALL diagonal terms, so every stream
%     pays for the weakest one -> lower SNR than the receiver at low and
%     medium SNR (mean gain about 0.7 instead of 1).
%   - Deep fades: both are dominated by the smallest eigenvalue lambda_min of
%     H^H H. For an N x N complex Gaussian H, N lambda_min ~ Exp(1)
%     (Edelman), so the precoder SNR rho N / tr(...) ~ rho N lambda_min has
%     the same exponential tail as the receiver -> same diversity order 1 and
%     the curves meet at high SNR.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(304);

%% 1. Simulation
snr = 0:2.5:40;
cfg = {'zf_rx', 4; 'zf_tx', 4; 'zf_rx', 8; 'zf_tx', 8};
names = {'4 x 4 ZF receiver', '4 x 4 ZF precoder', '8 x 8 ZF receiver', '8 x 8 ZF precoder'};
B = zeros(size(cfg, 1), numel(snr));
for i = 1:size(cfg, 1)
    B(i, :) = mimo_ber_sim(cfg{i, 1}, snr, struct('NT', cfg{i, 2}, 'NR', cfg{i, 2}));
end
T = ber_mrc_theory(1, snr);

%% 2. Effective SNR statistics (why the precoder is worse)
K = 2e4;
fprintf('Mean / median effective SNR gain per stream (x rho), %d channels\n', K);
for N = [4 8]
    gR = zeros(N, K);  gT = zeros(1, K);
    for k = 1:K
        H = (randn(N) + 1j*randn(N)) / sqrt(2);
        D = real(diag(inv(H' * H)));
        gR(:, k) = 1 ./ D;
        gT(k) = N / sum(D);
    end
    fprintf('  %d x %d  receiver: mean %.3f, median %.3f | precoder: mean %.3f, median %.3f\n', ...
            N, N, mean(gR(:)), median(gR(:)), mean(gT), median(gT));
    fprintf('          deep-fade tail P(gain < 0.01): receiver %.4f, precoder %.4f (Exp(1): 0.0100)\n', ...
            mean(gR(:) < 0.01), mean(gT < 0.01));
end

fprintf('\nBER\n  SNR  |'); fprintf(' %-18s |', names{:}); fprintf(' SISO theory\n');
for k = 1:2:numel(snr)
    fprintf('  %4.1f |', snr(k));  fprintf('     %.2e       |', B(:, k));  fprintf(' %.2e\n', T(k));
end
x = @(r) interp1(log10(r(~isnan(r))), snr(~isnan(r)), -2);
fprintf('SNR at BER 1e-2 [dB]: Rx 4x4 %.1f, Tx 4x4 %.1f, Rx 8x8 %.1f, Tx 8x8 %.1f\n', ...
        x(B(1, :)), x(B(2, :)), x(B(3, :)), x(B(4, :)));

%% 3. Plot
figure('Name', 'HW3 P2 ZF', 'Position', [60 100 650 480]);
cl = lines(2);  mk = {'o-', 's--'};
for i = 1:size(cfg, 1)
    semilogy(snr, B(i, :), mk{1 + strcmp(cfg{i, 1}, 'zf_tx')}, 'Color', cl(1 + (cfg{i, 2} == 8), :), ...
             'LineWidth', 1.4); hold on;
end
semilogy(snr, T, 'w:', 'LineWidth', 1.0); hold off;
grid on; ylim([1e-5 0.5]);
xlabel('SNR per stream (dB)'); ylabel('BER');
title('ZF precoder vs ZF receiver (QPSK, Rayleigh)');
legend([names, {'SISO Rayleigh theory'}], 'Location', 'southwest');
exportgraphics(gcf, fullfile(thisDir, 'fig_P2_zf_precoder_vs_receiver.png'), 'Resolution', 150);
