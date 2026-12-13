%% P4_ser_rayleigh_eq.m
% Author : PARK, SEHO
% Task   : Homework 1 - Problem 4
%
% Objective
%   Use r = y / (hR + j hI) instead of y (one-tap zero-forcing equalizer
%   with known h) and measure the SER. Compare with Problem 3 (no channel
%   knowledge) and with AWGN (Problems 1, 2).
%
% Theoretical background
%   - r = x + n / h : rotation and scaling are removed, the constellation is
%     back on the grid. The noise is amplified by 1/|h|, so the
%     instantaneous SNR is gamma |h|^2 with |h|^2 ~ Exp(1).
%   - Average over the fades: Ps = int Ps_AWGN(g) exp(-g/gamma)/gamma dg.
%     For large gamma Ps ~ c / gamma: only one decade per 10 dB (diversity
%     order 1), because deep fades (|h|^2 small) dominate the errors.
%   - Rayleigh penalty vs AWGN at SER 1e-3 is around 15-20 dB.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(104);

%% 1. Simulation
M     = [4 16 64];
EsN0  = 0:2.5:45;
names = {'QPSK', '16-QAM', '64-QAM'};
serE = zeros(numel(M), numel(EsN0));  serT = serE;  serA = serE;
for m = 1:numel(M)
    serE(m, :) = ser_sim(M(m), EsN0, 'rayleigh_eq');
    serT(m, :) = ser_theory(M(m), EsN0, 'rayleigh');
    serA(m, :) = ser_theory(M(m), EsN0);
end

%% 2. Print
fprintf('Rayleigh with r = y/h  (simulation / theory)\n');
fprintf('  Es/N0 |      QPSK        |      16-QAM      |      64-QAM\n');
for i = 1:2:numel(EsN0)
    fprintf('  %4.1f  |', EsN0(i));
    fprintf(' %.2e/%.2e |', [serE(:, i) serT(:, i)].');
    fprintf('\n');
end
fprintf('\nPenalty of Rayleigh fading at SER = 1e-3 (theory)\n');
for m = 1:numel(M)
    a = fzero(@(x) log10(ser_theory(M(m), x)) + 3, [0 40]);
    r = fzero(@(x) log10(ser_theory(M(m), x, 'rayleigh')) + 3, [10 60]);
    fprintf('  %-7s: AWGN %5.2f dB, Rayleigh %5.2f dB -> penalty %5.2f dB\n', names{m}, a, r, r - a);
end
i30 = find(EsN0 == 30);  i40 = find(EsN0 == 40);
fprintf('Slope between 30 and 40 dB [decades / 10 dB]: %.2f %.2f %.2f (diversity order 1)\n', ...
        -(log10(serT(:, i40)) - log10(serT(:, i30))));

%% 3. Plot
figure('Name', 'HW1 P4 Rayleigh equalized', 'Position', [60 100 1200 450]);
subplot(1, 2, 1);
for m = 1:numel(M)
    semilogy(EsN0, serE(m, :), 'o', 'LineWidth', 1.3); hold on;
end
set(gca, 'ColorOrderIndex', 1);
for m = 1:numel(M)
    semilogy(EsN0, serT(m, :), '-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
set(gca, 'ColorOrderIndex', 1);
for m = 1:numel(M)
    semilogy(EsN0, serA(m, :), ':', 'LineWidth', 1.0, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([1e-5 1]);
xlabel('E_s/N_0 (dB)'); ylabel('Symbol error rate');
title('r = y/h (marker: sim, line: Rayleigh theory, dotted: AWGN)');
legend(names, 'Location', 'southwest');

subplot(1, 2, 2);
for m = 1:numel(M)
    semilogy(EsN0 - 10*log10(log2(M(m))), serE(m, :), 'o-', 'LineWidth', 1.3); hold on;
end
hold off; grid on; ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)'); ylabel('Symbol error rate');
title('Same results vs E_b/N_0');
legend(names, 'Location', 'southwest');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P4_ser_rayleigh_eq.png'), 'Resolution', 150);
