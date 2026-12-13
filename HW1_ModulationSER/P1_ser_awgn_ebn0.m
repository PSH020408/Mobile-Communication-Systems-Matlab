%% P1_ser_awgn_ebn0.m
% Author : PARK, SEHO
% Task   : Homework 1 - Problem 1
%
% Objective
%   Measure the symbol error rate (SER) of QPSK, 16-QAM and 64-QAM in AWGN
%   and plot it against Eb/N0 (SNR per bit). Modulation and detection use
%   only my own functions (qam_mapper from Part 1, qam_slicer); randn is the
%   only random generator used for noise.
%
% Theoretical background
%   - Es/N0 = Eb/N0 + 10 log10(log2 M)      (k = log2 M bits per symbol)
%   - Ps = 1 - (1 - p)^2,  p = 2(1 - 1/sqrt(M)) Q(sqrt(3 Es/N0 / (M - 1)))
%   - Higher order: more bits per symbol but points closer together
%     -> at the same Eb/N0 the SER grows with M.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(101);

%% 1. Simulation
M     = [4 16 64];
EbN0  = 0:1:20;
names = {'QPSK', '16-QAM', '64-QAM'};
serS = zeros(numel(M), numel(EbN0));  serT = serS;
for m = 1:numel(M)
    EsN0 = EbN0 + 10*log10(log2(M(m)));             % SNR per symbol used by the channel
    serS(m, :) = ser_sim(M(m), EsN0, 'awgn');
    serT(m, :) = ser_theory(M(m), EsN0);
end

%% 2. Print
fprintf('SER in AWGN vs Eb/N0  (simulation / theory)\n');
fprintf('  Eb/N0 |      QPSK        |      16-QAM      |      64-QAM\n');
for i = 1:2:numel(EbN0)
    fprintf('  %4.1f  |', EbN0(i));
    fprintf(' %.2e/%.2e |', [serS(:, i) serT(:, i)].');
    fprintf('\n');
end
fprintf('Largest relative deviation where SER > 1e-4: %.1f %%\n', ...
        100*max(abs(serS(serT > 1e-4) - serT(serT > 1e-4)) ./ serT(serT > 1e-4)));

%% 3. Plot
figure('Name', 'HW1 P1 SER vs Eb/N0', 'Position', [60 100 650 480]);
for m = 1:numel(M)
    semilogy(EbN0, serS(m, :), 'o', 'LineWidth', 1.3); hold on;
end
set(gca, 'ColorOrderIndex', 1);
for m = 1:numel(M)
    semilogy(EbN0, serT(m, :), '-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)'); ylabel('Symbol error rate');
title('AWGN, SER vs SNR per bit (marker: sim, line: theory)');
legend(names, 'Location', 'southwest');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_ser_awgn_ebn0.png'), 'Resolution', 150);
