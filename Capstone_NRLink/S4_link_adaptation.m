%% S4_link_adaptation.m
% Author : PARK, SEHO
% Task   : Capstone - Step 4: throughput and a simple link adaptation
%
% Objective
%   Measure the throughput of six transmission settings (SFBC or 2-layer
%   SM, each with QPSK / 16-QAM / 64-QAM, code rate 1/2) with the realistic
%   receiver, and build the envelope that an ideal link adaptation would
%   follow (choose the best setting for every SNR). Compare it with the
%   2 x 2 Shannon capacity.
%
% Builds on
%   Homework 1 Extension 1 (efficiency vs SNR, gap to Shannon), Part 5 Step 6
%   (diversity at low SNR, multiplexing at high SNR).
%
% Theoretical background
%   - Throughput = (1 - BLER) x TB size / slot (0.5 ms).
%   - Peak spectral efficiency of a setting = layers x log2(M) x 1/2 x overhead
%     (overhead: 11 of 14 symbols carry data, CP 36/548).
%   - Ergodic 2 x 2 capacity, equal power: E[ log2 det(I + SNR/2 H H^H) ].
%   - Only code rate 1/2 is used here (NR has about 28 MCS with LDPC rates
%     from ~0.08 to ~0.93), so the envelope has coarse steps and saturates at
%     4.4 bit/s/Hz. The remaining gap to capacity is what a finer MCS table,
%     a stronger code (LDPC) and more layers would close.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part2_WirelessChannel', 'Step06_Doppler'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(404);
cfg = nr_config;

%% 1. Simulation
snr = -5:2.5:32.5;
stg = {'txd', 4; 'txd', 16; 'txd', 64; 'sm', 4; 'sm', 16; 'sm', 64};
names = {'SFBC QPSK', 'SFBC 16QAM', 'SFBC 64QAM', 'SM QPSK', 'SM 16QAM', 'SM 64QAM'};
SE = zeros(size(stg, 1), numel(snr));  BL = SE;  K = zeros(1, size(stg, 1));
for c = 1:size(stg, 1)
    r = nr_link_sim(cfg, struct('mode', stg{c, 1}, 'M', stg{c, 2}, 'profile', 'TDLC300', ...
                                'speed', 30, 'snrDb', snr, 'nSlots', 60));
    SE(c, :) = r.se;  BL(c, :) = r.bler;  K(c) = r.K;
    fprintf('%-11s done: TB %5d bits, peak %.2f bit/s/Hz (%.1f Mbit/s)\n', names{c}, K(c), ...
            K(c)/cfg.slot/(cfg.Nsc*cfg.scs), K(c)/cfg.slot/1e6);
end
[env, best] = max(SE, [], 1);

%% 2. Capacity reference
Hc = (randn(2, 2, 2e4) + 1j*randn(2, 2, 2e4)) / sqrt(2);
cap = zeros(size(snr));
for i = 1:numel(snr)
    r = 10^(snr(i)/10);
    v = zeros(1, size(Hc, 3));
    for k = 1:size(Hc, 3)
        v(k) = real(log2(det(eye(2) + r/2 * Hc(:, :, k) * Hc(:, :, k)')));
    end
    cap(i) = mean(v);
end
ovh = numel(cfg.dataSym)/cfg.nSym * cfg.N/cfg.Ls;

%% 3. Print
fprintf('\nLink adaptation (best setting per SNR), TDL-C 300, 30 km/h\n');
fprintf('  SNR  | best setting | SE [bit/s/Hz] | throughput [Mbit/s] | capacity x overhead | ratio\n');
for i = 1:numel(snr)
    fprintf('  %5.1f | %-12s |     %5.2f     |       %6.1f        |       %5.2f         | %3.0f %%\n', ...
            snr(i), names{best(i)}, env(i), env(i)*cfg.Nsc*cfg.scs/1e6, cap(i)*ovh, 100*env(i)/(cap(i)*ovh));
end
sw = find(best >= 4, 1);
if ~isempty(sw), fprintf('First SNR where 2-layer SM is chosen: %.1f dB\n', snr(sw)); end

%% 4. Plot
figure('Name', 'Capstone S4', 'Position', [60 100 1300 480]);
subplot(1, 2, 1);
cl = lines(3);
for c = 1:size(stg, 1)
    st = '-';  if c > 3, st = '--'; end
    plot(snr, SE(c, :), st, 'Color', cl(mod(c-1, 3) + 1, :), 'LineWidth', 1.4); hold on;
end
plot(snr, env, 'w-', 'LineWidth', 2.4);
plot(snr, cap * ovh, ':', 'Color', [0.7 0.7 0.7], 'LineWidth', 1.4); hold off;
grid on; xlabel('SNR per Rx antenna (dB)'); ylabel('Spectral efficiency (bit/s/Hz)');
title('Throughput of each setting and adaptive envelope');
legend([names, {'adaptive (best)', '2x2 capacity x overhead'}], 'Location', 'northwest');
subplot(1, 2, 2);
stairs(snr, best, 'LineWidth', 1.6); grid on;
set(gca, 'YTick', 1:6, 'YTickLabel', names); ylim([0.5 6.5]);
xlabel('SNR per Rx antenna (dB)'); title('Selected setting');

%% 5. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_S4_link_adaptation.png'), 'Resolution', 150);
