%% E1_linear_receivers.m
% Author : PARK, SEHO
% Task   : Homework 3 - Extension 1 (ZF vs MMSE, and extra receive antennas)
%
% Objective
%   (a) Compare the ZF receiver of Problem 2 with the linear MMSE receiver
%       for 4 x 4 spatial multiplexing.
%   (b) Keep 4 streams but add receive antennas (4 x 4, 4 x 6, 4 x 8) and
%       verify the diversity order N_R - N_T + 1 of the ZF receiver.
%
% Why this extension?
%   ZF in a square system has no diversity at all (Problem 2). Real base
%   stations (5G massive MIMO) use many more antennas than streams; this is
%   what restores diversity and makes simple linear receivers good enough.
%
% Theoretical background
%   - MMSE: s_hat = (H^H H + N0 I)^-1 H^H y. It does not invert weak
%     eigenvalues completely, trading a little residual interference for
%     much less noise enhancement. At high SNR (N0 -> 0) it becomes ZF.
%   - ZF with N_R > N_T: stream SNR / rho ~ Gamma(N_R - N_T + 1, 1)
%     -> BER = ber_mrc_theory(N_R - N_T + 1, SNR)  (same as MRC with that many branches)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(311);

%% 1. (a) ZF vs MMSE, 4 x 4
snr = 0:2.5:40;
Ba = [mimo_ber_sim('zf_rx',   snr, struct('NT', 4, 'NR', 4)); ...
      mimo_ber_sim('mmse_rx', snr, struct('NT', 4, 'NR', 4))];

%% 2. (b) 4 streams, 4 / 6 / 8 receive antennas (ZF)
NRs = [4 6 8];
Bb = zeros(numel(NRs), numel(snr));  Tb = Bb;
for i = 1:numel(NRs)
    Bb(i, :) = mimo_ber_sim('zf_rx', snr, struct('NT', 4, 'NR', NRs(i)));
    Tb(i, :) = ber_mrc_theory(NRs(i) - 4 + 1, snr);
end

%% 3. Print
fprintf('(a) 4 x 4: BER ZF / MMSE\n');
for k = 1:2:numel(snr)
    fprintf('  %4.1f dB : %.2e / %.2e\n', snr(k), Ba(:, k));
end
x = @(r, t) interp1(log10(r(~isnan(r))), snr(~isnan(r)), t);
fprintf('  SNR at BER 1e-2: ZF %.1f dB, MMSE %.1f dB -> MMSE gain %.1f dB\n', ...
        x(Ba(1, :), -2), x(Ba(2, :), -2), x(Ba(1, :), -2) - x(Ba(2, :), -2));
fprintf('(b) ZF with 4 streams: SNR at BER 1e-3, sim / theory [dB]\n');
for i = 1:numel(NRs)
    fprintf('  4 x %d (diversity %d): %.1f / %.1f\n', NRs(i), NRs(i) - 3, ...
            x(Bb(i, :), -3), fzero(@(v) log10(ber_mrc_theory(NRs(i) - 3, v)) + 3, [-10 60]));
end

%% 4. Plot
figure('Name', 'HW3 E1 Linear receivers', 'Position', [60 100 1200 450]);
subplot(1, 2, 1);
semilogy(snr, Ba(1, :), 'o-', 'LineWidth', 1.4); hold on;
semilogy(snr, Ba(2, :), 's-', 'LineWidth', 1.4);
semilogy(snr, ber_mrc_theory(1, snr), 'w:'); hold off;
grid on; ylim([1e-5 0.5]); xlabel('SNR per stream (dB)'); ylabel('BER');
title('(a) 4 x 4: ZF vs MMSE receiver');
legend('ZF', 'MMSE', 'SISO Rayleigh theory', 'Location', 'southwest');
subplot(1, 2, 2);
cl = lines(numel(NRs));
for i = 1:numel(NRs)
    semilogy(snr, Bb(i, :), 'o', 'Color', cl(i, :), 'LineWidth', 1.3); hold on;
    semilogy(snr, Tb(i, :), '-', 'Color', cl(i, :), 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([1e-6 0.5]); xlabel('SNR per stream (dB)'); ylabel('BER');
title('(b) 4 streams, ZF: diversity N_R - N_T + 1 (line: theory)');
legend(arrayfun(@(n) sprintf('4 x %d', n), NRs, 'UniformOutput', false), 'Location', 'southwest');
exportgraphics(gcf, fullfile(thisDir, 'fig_E1_linear_receivers.png'), 'Resolution', 150);
