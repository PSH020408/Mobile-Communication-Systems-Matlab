%% S3_bler_modes.m
% Author : PARK, SEHO
% Task   : Capstone - Step 3: end-to-end BLER, diversity vs multiplexing
%
% Objective
%   Run the complete link (coding, QAM, MIMO, OFDM, TDL-C channel, PSS sync,
%   CFO correction, DMRS estimation, detection, Viterbi decoding) and compare
%   three ways to carry the SAME data rate (2 information bits per RE):
%     - 1 x 2,  16-QAM, rate 1/2            (receive diversity only)
%     - 2 x 2 SFBC (Alamouti), 16-QAM, 1/2  (transmit + receive diversity)
%     - 2 x 2 spatial multiplexing, QPSK, 1/2 x 2 layers (MMSE receiver)
%   Each with the realistic receiver and with a genie receiver (perfect
%   timing, CFO and channel) -> implementation loss.
%
% Builds on
%   Part 5 Step 6 / Homework 3: at the same rate, which wins and why.
%
% What to expect
%   - SFBC adds transmit diversity on top of MRC -> steeper BLER curve.
%   - SM needs only QPSK (more robust constellation) but has to separate two
%     layers (MMSE noise enhancement): which effect dominates depends on SNR.
%   - The realistic receiver loses some dB (LS estimation noise, residual
%     CFO, timing back-off, ISI from the TDL-C taps beyond the CP).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part2_WirelessChannel', 'Step06_Doppler'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(403);
cfg = nr_config;

%% 1. Simulation
snr = -2:2:24;
base = struct('profile', 'TDLC300', 'speed', 30, 'snrDb', snr, 'nSlots', 100);
cases = {'1x2, 16QAM',          'siso', 16, false; ...
         '2x2 SFBC, 16QAM',     'txd',  16, false; ...
         '2x2 SM, QPSK',        'sm',    4, false; ...
         '2x2 SFBC, 16QAM (genie)', 'txd', 16, true; ...
         '2x2 SM, QPSK (genie)',    'sm',   4, true};
R = cell(size(cases, 1), 1);
for c = 1:size(cases, 1)
    s = base;  s.mode = cases{c, 2};  s.M = cases{c, 3};
    s.perfectSync = cases{c, 4};  s.perfectCsi = cases{c, 4};
    R{c} = nr_link_sim(cfg, s);
    fprintf('%-26s done (TB = %d bits)\n', cases{c, 1}, R{c}.K);
end

%% 2. Print
fprintf('\nBLER, TDL-C 300 ns, 30 km/h, %d slots per point\n', base.nSlots);
fprintf('  SNR |'); fprintf(' %-24s|', cases{:, 1}); fprintf('\n');
for i = 1:numel(snr)
    fprintf('  %3d |', snr(i));
    for c = 1:size(cases, 1), fprintf('   %.2f                   |', R{c}.bler(i)); end
    fprintf('\n');
end
fprintf('\nSNR at BLER = 10 %% [dB]\n');
for c = 1:size(cases, 1)
    b = R{c}.bler;  j = find(b <= 0.1, 1);
    if isempty(j) || j == 1, v = NaN; else, v = interp1(b(j-1:j), snr(j-1:j), 0.1); end
    fprintf('  %-26s : %.1f\n', cases{c, 1}, v);
end
fprintf('Sync failures (realistic receivers): max %.3f over all points\n', ...
        max([R{1}.syncFail R{2}.syncFail R{3}.syncFail]));

%% 3. Plot
figure('Name', 'Capstone S3', 'Position', [60 100 760 520]);
cl = lines(3);
for c = 1:3
    semilogy(snr, max(R{c}.bler, 1e-3), 'o-', 'Color', cl(c, :), 'LineWidth', 1.6); hold on;
end
semilogy(snr, max(R{4}.bler, 1e-3), '--', 'Color', cl(2, :), 'LineWidth', 1.2);
semilogy(snr, max(R{5}.bler, 1e-3), '--', 'Color', cl(3, :), 'LineWidth', 1.2);
yline(0.1, ':', 'BLER 10 %', 'Color', [0.6 0.6 0.6]); hold off;
grid on; ylim([1e-3 1]); xlabel('SNR per Rx antenna (dB)'); ylabel('BLER');
title('Same rate (2 bit/RE): diversity vs multiplexing, TDL-C 300, 30 km/h');
legend(cases(:, 1), 'Location', 'southwest');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_S3_bler_modes.png'), 'Resolution', 150);
