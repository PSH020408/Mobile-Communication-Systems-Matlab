%% P1_2_mrt_vs_mrc.m
% Author : PARK, SEHO
% Task   : Homework 3 - Problem 1 (2)
%
% Objective
%   Replace MRC by maximum ratio transmission (MRT) and compare both with
%   the same number of antennas (MRT NT x 1 vs MRC 1 x NR, NT = NR = 2, 4).
%
% Theoretical background (lecture note 5, p.19)
%   - MRT: w = h* / ||h||, total transmit power 1:
%       y = h^T w s + n = ||h|| s + n  ->  SNR = rho ||h||^2
%   - MRC: z = h^H y / ||h|| = ||h|| s + n'  ->  SNR = rho ||h||^2
%   - Same SNR distribution -> identical BER (array gain AND diversity).
%   - The price is different: MRT needs the channel at the transmitter
%     (feedback or reciprocity), MRC only at the receiver.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(302);

%% 1. Simulation
snr = 0:2:30;
cfg = {'mrc', 2; 'mrt', 2; 'mrc', 4; 'mrt', 4};
names = {'1 x 2 MRC', '2 x 1 MRT', '1 x 4 MRC', '4 x 1 MRT'};
B = zeros(size(cfg, 1), numel(snr));  T = B;
for i = 1:size(cfg, 1)
    B(i, :) = mimo_ber_sim(cfg{i, 1}, snr, struct('NR', cfg{i, 2}, 'NT', cfg{i, 2}));
    T(i, :) = ber_mrc_theory(cfg{i, 2}, snr);
end
fprintf('MRT vs MRC: BER\n');
fprintf('  SNR  | 1x2 MRC  | 2x1 MRT  | 1x4 MRC  | 4x1 MRT  | theory L=2 | theory L=4\n');
for k = 1:2:numel(snr)
    fprintf('  %2d   |', snr(k));  fprintf(' %.2e |', B(:, k));
    fprintf('  %.2e  |  %.2e\n', T(1, k), T(3, k));
end
ok = ~isnan(B(1, :)) & ~isnan(B(2, :));
fprintf('mean |log10 BER_MRT - log10 BER_MRC|, 2 antennas: %.3f decades\n', mean(abs(log10(B(2, ok)) - log10(B(1, ok)))));

%% 2. Plot
figure('Name', 'HW3 P1(2) MRT vs MRC', 'Position', [60 100 650 480]);
plot_ber(snr, B, T, names, 'MRT vs MRC, same number of antennas');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_2_mrt_vs_mrc.png'), 'Resolution', 150);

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
