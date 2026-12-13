%% E2_realistic_csi.m
% Author : PARK, SEHO
% Task   : Homework 3 - Extension 2 (diversity under realistic conditions)
%
% Objective
%   Problems 1-2 assumed independent antennas and perfect channel knowledge.
%   (a) Correlated receive antennas: how much of the 1 x 4 MRC diversity is
%       lost when the antennas are close together?
%   (b) MRT needs the channel at the transmitter. With a quantized feedback
%       codebook (LTE / NR Type-I style co-phasing, 1 or 2 bits) or with
%       outdated feedback, does MRT still beat Alamouti, which needs no
%       feedback at all?
%
% Why this extension?
%   This is the practical question behind closed-loop (codebook precoding)
%   versus open-loop (transmit diversity) modes in LTE / 5G NR.
%
% Theoretical background
%   (a) R(i,j) = c^|i-j|. The diversity order stays 4 for |c| < 1, but the
%       effective number of independent branches drops -> curve moves right.
%   (b) Co-phasing codebook w = [1; e^{j phi}]/sqrt(2), phi in {0, pi} (1 bit)
%       or {0, pi/2, pi, 3pi/2} (2 bits). Ideal MRT gains 3 dB over Alamouti;
%       2-bit co-phasing loses only ~0.7 dB of it. Outdated CSI
%       h_T = rho h + sqrt(1 - rho^2) w loses diversity.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(312);

%% 1. (a) Correlated receive antennas, 1 x 4 MRC
snr = 0:2:30;
cs  = [0 0.7 0.95];
Ba = zeros(numel(cs), numel(snr));
for i = 1:numel(cs)
    Ba(i, :) = mimo_ber_sim('mrc', snr, struct('NR', 4, 'corrRx', cs(i)));
end
x = @(r, t) interp1(log10(r(~isnan(r))), snr(~isnan(r)), t, 'linear', NaN);
fprintf('(a) 1 x 4 MRC, exponential Rx correlation: SNR at BER 1e-4\n');
for i = 1:numel(cs)
    fprintf('  c = %.2f : %.1f dB\n', cs(i), x(Ba(i, :), -4));
end

%% 2. (b) MRT with limited / outdated feedback vs Alamouti (2 x 1)
cfg = {'mrt', struct('NT', 2), 'MRT, ideal CSI'; ...
       'mrt', struct('NT', 2, 'cbBits', 2), 'MRT, 2-bit codebook'; ...
       'mrt', struct('NT', 2, 'cbBits', 1), 'MRT, 1-bit codebook'; ...
       'mrt', struct('NT', 2, 'csiRho', 0.9), 'MRT, outdated CSI (\rho = 0.9)'; ...
       'alamouti', struct('NR', 1), 'Alamouti (no feedback)'; ...
       'mrc', struct('NR', 1), '1 x 1'};
Bb = zeros(size(cfg, 1), numel(snr));
for i = 1:size(cfg, 1)
    Bb(i, :) = mimo_ber_sim(cfg{i, 1}, snr, cfg{i, 2});
end
fprintf('(b) 2 x 1 transmit schemes: SNR at BER 1e-3 [dB]\n');
for i = 1:size(cfg, 1)
    fprintf('  %-34s : %.2f\n', strrep(cfg{i, 3}, '\rho', 'rho'), x(Bb(i, :), -3));
end
fprintf('  (theory: ideal MRT 3.01 dB better than Alamouti)\n');

%% 3. Plot
figure('Name', 'HW3 E2 Realistic CSI', 'Position', [60 100 1250 460]);
subplot(1, 2, 1);
for i = 1:numel(cs)
    semilogy(snr, Ba(i, :), 'o-', 'LineWidth', 1.4); hold on;
end
semilogy(snr, ber_mrc_theory(4, snr), 'w:'); semilogy(snr, ber_mrc_theory(1, snr), ':', 'Color', [0.6 0.6 0.6]);
hold off; grid on; ylim([1e-6 0.5]); xlabel('SNR per branch (dB)'); ylabel('BER');
title('(a) 1 x 4 MRC with correlated antennas');
legend([arrayfun(@(c) sprintf('c = %.2f', c), cs, 'UniformOutput', false), {'theory, independent', 'theory, 1 x 1'}], ...
       'Location', 'southwest');
subplot(1, 2, 2);
for i = 1:size(cfg, 1)
    semilogy(snr, Bb(i, :), 'o-', 'LineWidth', 1.3, 'MarkerSize', 5); hold on;
end
hold off; grid on; ylim([1e-6 0.5]); xlabel('SNR (dB)'); ylabel('BER');
title('(b) 2 x 1: closed loop (MRT) vs open loop (Alamouti)');
legend(cfg(:, 3), 'Location', 'southwest');
exportgraphics(gcf, fullfile(thisDir, 'fig_E2_realistic_csi.png'), 'Resolution', 150);
