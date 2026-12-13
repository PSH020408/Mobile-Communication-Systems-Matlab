%% P05_integer_cfo.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 5 / 6 - Integer CFO Estimation with a Known Pilot
%
% Objective
%   Estimate the integer part of the CFO (whole subcarriers), which the CP
%   cannot see, by correlating the received pilot symbol with the known
%   pilot over candidate shifts (lecture p.27).
%
% Why this practice?
%   The CP-based estimator of Step 4 only sees the fractional part of the
%   CFO (|eps| < 0.5). A larger oscillator error shifts the whole spectrum
%   by whole subcarriers (Step 2), which must be found separately.
%
% Theoretical background
%   - Integer CFO d0: Y(k) = Z(k - d0)  (+ common phase)
%   - d_opt = argmax_d | sum_k Y(k + d) Z*(k) |      (lecture p.27)
%   - The correlation adds N terms coherently at the right shift and
%     incoherently otherwise, so it works even at negative SNR.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(5);

%% 1. Settings
N = 1024;  Ncp = 72;
dRange = -10:10;
Z = qam_mapper(info_source(2*N), 4);              % known QPSK pilot symbol
snrList = -30:2.5:0;
trials  = 400;

%% 2. Probability of correct detection vs SNR (AWGN)
pc = zeros(size(snrList));
for i = 1:numel(snrList)
    ok = 0;
    for t = 1:trials
        d0 = randi([-8 8]);
        r  = awgn_channel(apply_cfo(ofdm_mod(Z, Ncp), d0, N), snrList(i));
        Y  = ofdm_demod(r, N, Ncp, 1);
        ok = ok + (ifo_estimate(Y, Z, dRange) == d0);
    end
    pc(i) = ok / trials;
end
fprintf('P(correct integer CFO), N = %d, search range %d..%d, AWGN\n', N, dRange(1), dRange(end));
for i = 1:numel(snrList)
    fprintf('  SNR %6.1f dB : %.2f\n', snrList(i), pc(i));
end

%% 3. Example metric at -10 dB, d0 = 3
r = awgn_channel(apply_cfo(ofdm_mod(Z, Ncp), 3, N), -10);
[dHat, m] = ifo_estimate(ofdm_demod(r, N, Ncp, 1), Z, dRange);
fprintf('\nExample: true d0 = 3, estimate %d, peak / second peak = %.1f\n', ...
        dHat, max(m) / max(m(m < max(m))));

%% 4. Plot
figure('Name', 'P05 Integer CFO', 'Position', [40 100 1250 450]);

subplot(1, 2, 1);
stem(dRange, m / max(m), 'filled', 'LineWidth', 1.3); hold on;
xline(3, ':', 'true d_0', 'Color', [0.6 0.6 0.6]); hold off;
grid on; xlim([-10.5 10.5]); ylim([0 1.1]);
xlabel('Candidate d'); ylabel('Normalized |\Sigma_k Y(k+d) Z^*(k)|');
title('Correlation with the known pilot, SNR = -10 dB');

subplot(1, 2, 2);
plot(snrList, pc, 'o-', 'LineWidth', 1.4);
grid on; ylim([0 1.05]);
xlabel('SNR (dB)'); ylabel('P(correct)');
title(sprintf('Integer CFO detection, N = %d (AWGN)', N));

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P05_integer_cfo.png'), 'Resolution', 150);
