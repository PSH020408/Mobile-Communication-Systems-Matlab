%% P06_diversity_vs_multiplexing.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 6 / 6 - Diversity vs Multiplexing: Shannon capacity
%
% Objective
%   Compare the two ways of using a 2 x 2 MIMO channel with the Shannon
%   capacity of the lecture: one stream with diversity / array gain (higher
%   SNR) or two streams with multiplexing gain (ZF, lower SNR per stream).
%   Find the SNR at which multiplexing becomes the better choice.
%
% Why this practice?
%   The lecture concludes that the technique must adapt to the user
%   (p.31-32): an edge user needs SNR (diversity), an inner user has enough
%   SNR to profit from multiple streams (multiplexing). The data-rate
%   formulas of p.2-3 make the same point.
%
% Theoretical background
%   - SISO:          C = log2(1 + SNR)
%   - Lecture p.3 (ideal M x M, equal power): C = M log2(1 + SNR/M)
%   - Diversity, one stream (Tx + Rx beamforming along the strongest
%     eigenvector): C = log2(1 + SNR lambda_max(H^H H))
%   - Multiplexing, 2 streams with ZF:  C = sum_k log2(1 + (SNR/2) / [(H^H H)^-1]_kk)
%   Averaged over Rayleigh channels.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
rng(6);

%% 1. Channel statistics (2 x 2 Rayleigh)
K = 2e4;
lmax = zeros(1, K);  dinv = zeros(2, K);  h11 = zeros(1, K);
for k = 1:K
    H = (randn(2) + 1j*randn(2)) / sqrt(2);
    A = H' * H;
    lmax(k) = max(real(eig(A)));
    Ai = inv(A);
    dinv(:, k) = real(diag(Ai));
    h11(k) = abs(H(1, 1))^2;
end

%% 2. Capacity vs SNR
snrDb = -10:1:40;  snr = 10.^(snrDb/10);
C_siso = zeros(size(snr));  C_div = C_siso;  C_mux = C_siso;
for i = 1:numel(snr)
    C_siso(i) = mean(log2(1 + snr(i)*h11));
    C_div(i)  = mean(log2(1 + snr(i)*lmax));
    C_mux(i)  = mean(sum(log2(1 + (snr(i)/2) ./ dinv), 1));
end
C_ideal1 = log2(1 + snr);
C_ideal2 = 2*log2(1 + snr/2);
iX = find(C_mux > C_div, 1);
fprintf('2 x 2 Rayleigh, average capacity [bit/s/Hz]\n');
fprintf('  SNR    | SISO  | diversity (1 stream) | multiplexing (2 streams, ZF) | lecture: 1 vs 2 streams (AWGN)\n');
for d = [-10 0 10 20 30 40]
    i = find(snrDb == d);
    fprintf('  %3d dB | %5.2f |        %5.2f         |            %5.2f             |   %5.2f vs %5.2f\n', ...
            d, C_siso(i), C_div(i), C_mux(i), C_ideal1(i), C_ideal2(i));
end
fprintf('  multiplexing overtakes diversity above about %d dB\n', snrDb(iX));
fprintf('  slope at high SNR [bit/s/Hz per 3 dB]: diversity %.2f, multiplexing %.2f (= number of streams)\n', ...
        (C_div(end) - C_div(end-3)), (C_mux(end) - C_mux(end-3)));

%% 3. Plot
figure('Name', 'P06 Diversity vs Multiplexing', 'Position', [40 100 1300 450]);

subplot(1, 2, 1);
plot(snrDb, C_siso, ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.3); hold on;
plot(snrDb, C_div, 'LineWidth', 1.6);
plot(snrDb, C_mux, 'LineWidth', 1.6);
plot(snrDb, max(C_div, C_mux), 'w--', 'LineWidth', 1.0);
xline(snrDb(iX), ':', 'switch point', 'Color', [0.6 0.6 0.6], 'LabelVerticalAlignment', 'bottom'); hold off;
grid on; xlabel('SNR (dB)'); ylabel('Average capacity (bit/s/Hz)');
title('2 x 2 Rayleigh MIMO');
legend('SISO', 'diversity (1 stream)', 'multiplexing (2 streams, ZF)', 'adaptive', ...
       'Location', 'northwest');

subplot(1, 2, 2);
plot(snrDb, C_mux ./ C_div, 'LineWidth', 1.6); hold on;
plot(snrDb, C_ideal2 ./ C_ideal1, '--', 'LineWidth', 1.3);
yline(1, ':', 'Color', [0.6 0.6 0.6]); yline(2, ':', 'L = 2', 'Color', [0.6 0.6 0.6]); hold off;
grid on; ylim([0 2.2]);
xlabel('SNR (dB)'); ylabel('Capacity ratio  multiplexing / diversity');
title('Edge UE (low SNR): diversity, inner UE (high SNR): multiplexing');
legend('2 x 2 Rayleigh (ZF vs beamforming)', 'lecture p.3: 2 log2(1+SNR/2) / log2(1+SNR)', ...
       'Location', 'southeast');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P06_diversity_vs_multiplexing.png'), 'Resolution', 150);
