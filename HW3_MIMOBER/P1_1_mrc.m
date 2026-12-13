%% P1_1_mrc.m
% Author : PARK, SEHO
% Task   : Homework 3 - Problem 1 (1)
%
% Objective
%   QPSK over Rayleigh fading with one transmit antenna and 1, 2 or 4
%   receive antennas combined by MRC. Measure the BER and explain the result.
%
% Theoretical background (lecture note 5, p.22-24)
%   - z = h^H y = ||h||^2 s + h^H n  -> SNR  rho ||h||^2,  ||h||^2 ~ Gamma(NR, 1)
%   - Array gain: average SNR x NR (curves shift left by 10 log10 NR dB)
%   - Diversity gain: BER ~ (1/SNR)^NR at high SNR
%     -> slope of 1, 2, 4 decades per 10 dB.
%   - Exact BER: ber_mrc_theory(NR, SNR).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(301);

%% 1. Simulation
snr = 0:2:30;
NRs = [1 2 4];
B = zeros(numel(NRs), numel(snr));  T = B;
for i = 1:numel(NRs)
    B(i, :) = mimo_ber_sim('mrc', snr, struct('NR', NRs(i)));
    T(i, :) = ber_mrc_theory(NRs(i), snr);
end
fprintf('QPSK, Rayleigh, MRC: BER (simulation / theory)\n');
fprintf('  SNR  |      1x1          |      1x2          |      1x4\n');
for k = 1:2:numel(snr)
    fprintf('  %2d   |', snr(k));  fprintf(' %.2e/%.2e |', [B(:, k) T(:, k)].');  fprintf('\n');
end
i20 = find(snr == 20);  i30 = find(snr == 30);
fprintf('Theory slope 20 -> 30 dB [decades]: %.2f %.2f %.2f\n', -(log10(T(:, i30)) - log10(T(:, i20))));
fprintf('SNR for BER 1e-3 [dB]: 1x1 %.1f, 1x2 %.1f, 1x4 %.1f\n', ...
        arrayfun(@(L) fzero(@(x) log10(ber_mrc_theory(L, x)) + 3, [-10 50]), NRs));

%% 2. Plot
figure('Name', 'HW3 P1(1) MRC', 'Position', [60 100 650 480]);
plot_ber(snr, B, T, {'1 x 1', '1 x 2 MRC', '1 x 4 MRC'}, 'QPSK, Rayleigh, MRC (marker: sim, line: theory)');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_1_mrc.png'), 'Resolution', 150);

function plot_ber(snr, B, T, names, ttl)
% Markers: simulation, lines: theory (same colour).
    cl = lines(size(B, 1));
    for i = 1:size(B, 1)
        semilogy(snr, B(i, :), 'o', 'Color', cl(i, :), 'LineWidth', 1.3); hold on;
    end
    for i = 1:size(T, 1)
        semilogy(snr, T(i, :), '-', 'Color', cl(i, :), 'LineWidth', 1.2, 'HandleVisibility', 'off');
    end
    hold off; grid on; ylim([1e-6 0.5]);
    xlabel('SNR (dB)'); ylabel('BER'); title(ttl);
    legend(names, 'Location', 'southwest');
end
