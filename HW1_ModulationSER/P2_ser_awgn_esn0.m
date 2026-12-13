%% P2_ser_awgn_esn0.m
% Author : PARK, SEHO
% Task   : Homework 1 - Problem 2
%
% Objective
%   Plot the same SER against Es/N0 (SNR per symbol) and explain why the
%   picture changes compared with Problem 1 and which comparison is fair.
%
% Theoretical background
%   - Es = k Eb with k = log2 M. Moving from the Eb/N0 axis to the Es/N0
%     axis shifts each curve to the right by 10 log10 k:
%       QPSK 3.01 dB, 16-QAM 6.02 dB, 64-QAM 7.78 dB.
%   - Eb/N0 axis: same energy spent per information bit  -> power efficiency.
%   - Es/N0 axis: same received SNR (same power, same symbol rate and
%     bandwidth) -> what a receiver actually sees; used for link adaptation.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(102);

%% 1. Simulation
M     = [4 16 64];
EsN0  = 0:1:30;
names = {'QPSK', '16-QAM', '64-QAM'};
serS = zeros(numel(M), numel(EsN0));  serT = serS;
for m = 1:numel(M)
    serS(m, :) = ser_sim(M(m), EsN0, 'awgn');
    serT(m, :) = ser_theory(M(m), EsN0);
end

%% 2. Required SNR for SER = 1e-3 on both axes
fprintf('Required SNR for SER = 1e-3 (theory)\n');
fprintf('  scheme  | Es/N0 [dB] | Eb/N0 [dB] | difference = 10log10(k)\n');
for m = 1:numel(M)
    f = @(x) log10(ser_theory(M(m), x)) + 3;
    es = fzero(f, [0 40]);
    eb = es - 10*log10(log2(M(m)));
    fprintf('  %-7s |   %6.2f   |   %6.2f   |  %.2f dB\n', names{m}, es, eb, es - eb);
end
fprintf('Gap 16-QAM vs QPSK: %.2f dB on Es/N0, %.2f dB on Eb/N0\n', ...
        fzero(@(x) log10(ser_theory(16, x)) + 3, [0 40]) - fzero(@(x) log10(ser_theory(4, x)) + 3, [0 40]), ...
        (fzero(@(x) log10(ser_theory(16, x)) + 3, [0 40]) - 6.02) - (fzero(@(x) log10(ser_theory(4, x)) + 3, [0 40]) - 3.01));

%% 3. Plot
figure('Name', 'HW1 P2 SER vs Es/N0', 'Position', [60 100 650 480]);
for m = 1:numel(M)
    semilogy(EsN0, serS(m, :), 'o', 'LineWidth', 1.3); hold on;
end
set(gca, 'ColorOrderIndex', 1);
for m = 1:numel(M)
    semilogy(EsN0, serT(m, :), '-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([1e-5 1]);
xlabel('E_s/N_0 (dB)'); ylabel('Symbol error rate');
title('AWGN, SER vs SNR per symbol (marker: sim, line: theory)');
legend(names, 'Location', 'southwest');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P2_ser_awgn_esn0.png'), 'Resolution', 150);
