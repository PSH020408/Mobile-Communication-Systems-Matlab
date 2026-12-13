%% S1_grid_and_sync.m
% Author : PARK, SEHO
% Task   : Capstone - Step 1: slot structure and synchronization
%
% Objective
%   Show the resource grid of the simplified 5G NR slot (PSS, DMRS, data)
%   and measure how reliably the receiver finds the slot start, the PSS
%   index (cell ID part) and the CFO in a TDL-C 300 ns channel.
%
% Builds on
%   Part 3 (OFDM, CP), Part 4 (timing, CFO, PSS), Part 2 (Jakes fading).
%
% Setup
%   mu = 1 (30 kHz), 24 PRB, N = 512, Ncp = 36, 1 Tx / 2 Rx, 30 km/h,
%   unknown start (20 ... 300 samples), CFO uniform in +-2 kHz (+-0.57 ppm).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part2_WirelessChannel', 'Step06_Doppler'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(401);
cfg = nr_config;

%% 1. Resource grid map
tx  = nr_slot_tx(cfg, 'sm', 4, 0);
map = zeros(cfg.Nsc, cfg.nSym);
map(:, cfg.dataSym) = 3;
map(cfg.pssSc, cfg.pssSym) = 1;
map(tx.dmrs(:, :, 1) ~= 0) = 2;
map(tx.dmrs(:, :, 2) ~= 0) = 4;
fprintf('Slot: %d data symbols x %d subcarriers = %d data REs per layer\n', ...
        numel(cfg.dataSym), cfg.Nsc, numel(cfg.dataSym)*cfg.Nsc);
fprintf('Overhead: PSS + DMRS symbols %d of 14, CP %.1f %%\n', 14 - numel(cfg.dataSym), 100*cfg.Ncp/cfg.Ls);

%% 2. One example: PSS correlation at 0 dB
nid2 = 1;  N0 = 1;
tx = nr_slot_tx(cfg, 'siso', 4, nid2);
ch = struct('profile', 'TDLC300', 'speed', 30, 'NR', 2, 'lead', 150, 'cfo', 1200, 'N0', N0);
y  = tdl_mimo_channel(tx.x, cfg, ch);
[nHat, idHat, cfoHat, metric] = nr_sync(y, cfg, 400);
fprintf('Example (0 dB): true start %d, estimate %d; PSS %d -> %d; CFO 1200 Hz -> %.0f Hz\n', ...
        ch.lead + cfg.Ncp + 1, nHat, nid2, idHat, cfoHat);

%% 3. Sync performance vs SNR
snr = -12:3:12;  T = 200;
pOk = zeros(size(snr));  tE = pOk;  cE = pOk;
for i = 1:numel(snr)
    ok = 0;  te = 0;  ce = 0;
    for t = 1:T
        id = randi([0 2]);
        tx = nr_slot_tx(cfg, 'siso', 4, id);
        ch = struct('profile', 'TDLC300', 'speed', 30, 'NR', 2, 'lead', randi([20 300]), ...
                    'cfo', 2000*(2*rand - 1), 'N0', 10^(-snr(i)/10));
        y = tdl_mimo_channel(tx.x, cfg, ch);
        [nh, ih, ch2] = nr_sync(y, cfg, 400);
        err = nh - (ch.lead + cfg.Ncp + 1);
        ok = ok + (ih == id && abs(err) <= cfg.Ncp/2);
        te = te + abs(err);
        ce = ce + (ch2 - ch.cfo)^2;
    end
    pOk(i) = ok/T;  tE(i) = te/T;  cE(i) = sqrt(ce/T);
end
fprintf('\nSync vs SNR (TDL-C 300 ns, 30 km/h, 2 Rx, %d slots per point)\n', T);
fprintf('  SNR [dB] | P(ID ok and |dt| <= Ncp/2) | mean |dt| [samples] | CFO rms error [Hz] (%% of SCS)\n');
for i = 1:numel(snr)
    fprintf('  %5d    |          %.3f            |       %6.2f        |   %6.1f  (%.2f %%)\n', ...
            snr(i), pOk(i), tE(i), cE(i), 100*cE(i)/cfg.scs);
end

%% 4. Plot
figure('Name', 'Capstone S1', 'Position', [40 80 1500 460]);
subplot(1, 3, 1);
imagesc(0:13, cfg.kIdx, map); axis xy;
colormap(gca, [0.12 0.12 0.12; 1 0.4 0.3; 1 0.85 0.2; 0.3 0.6 1; 0.6 1 0.4]);
clim([-0.5 4.5]);
xlabel('OFDM symbol in slot'); ylabel('Subcarrier k');
title('Slot grid: PSS (red), DMRS p1/p2 (yellow/green), data (blue)');
subplot(1, 3, 2);
plot(1:400, metric, 'LineWidth', 1.1); hold on;
xline(ch.lead + cfg.Ncp + 1, 'w:', 'true start'); hold off;
grid on; xlim([1 400]); xlabel('Candidate start (samples)'); ylabel('Normalized PSS metric');
title(sprintf('PSS correlation, 0 dB (true N_{ID}^{(2)} = %d)', nid2));
legend('PSS 0', 'PSS 1', 'PSS 2', 'Location', 'northeast');
subplot(1, 3, 3);
yyaxis left;  plot(snr, pOk, 'o-', 'LineWidth', 1.5); ylabel('P(sync success)'); ylim([0 1.05]);
yyaxis right; semilogy(snr, cE, 's-', 'LineWidth', 1.5); ylabel('CFO rms error (Hz)');
grid on; xlabel('SNR per Rx antenna (dB)');
title('Synchronization performance');

%% 5. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_S1_grid_and_sync.png'), 'Resolution', 150);
