%% S2_channel_estimation.m
% Author : PARK, SEHO
% Task   : Capstone - Step 2: DMRS channel estimation
%
% Objective
%   Measure the quality of the DMRS least-squares channel estimate
%   (normalized MSE over all data REs) for a slow and a fast user, with one
%   (front-loaded) or two DMRS symbols, and show what the estimate looks
%   like across frequency and time.
%
% Builds on
%   Homework 1 Extension 2 (noisy / outdated pilots), Part 2 (Doppler),
%   Part 3 (one-tap equalization needs H_k).
%
% Theoretical background
%   - LS on pilots: H_ls = H + n / D -> error variance N0 per pilot
%     (NMSE ~ 1/SNR, reduced a little by interpolation between pilots).
%   - One DMRS symbol: the channel is assumed constant over the slot ->
%     error floor when the channel changes (Doppler): NMSE ~ 2(1 - J0(2 pi fd dt)).
%   - Two DMRS symbols: linear interpolation in time removes most of it.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part2_WirelessChannel', 'Step06_Doppler'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(402);

%% 1. NMSE vs SNR
snr = 0:5:35;  T = 60;
cases = {'TDLA30, 3 km/h, 1 DMRS', 'TDLA30', 3, false; ...
         'TDLC300, 120 km/h, 1 DMRS', 'TDLC300', 120, false; ...
         'TDLC300, 120 km/h, 2 DMRS', 'TDLC300', 120, true; ...
         'TDLC300, 500 km/h, 1 DMRS', 'TDLC300', 500, false; ...
         'TDLC300, 500 km/h, 2 DMRS', 'TDLC300', 500, true};
nmse = zeros(size(cases, 1), numel(snr));
for c = 1:size(cases, 1)
    cfg = nr_config('dmrsAdd', cases{c, 4});
    for i = 1:numel(snr)
        e = 0;  p = 0;
        for t = 1:T
            tx = nr_slot_tx(cfg, 'siso', 4, 0);
            ch = struct('profile', cases{c, 2}, 'speed', cases{c, 3}, 'NR', 1, 'lead', 50, ...
                        'cfo', 0, 'N0', 10^(-snr(i)/10));
            [y, Ht] = tdl_mimo_channel(tx.x, cfg, ch);
            Y  = nr_ofdm_demod(y, cfg, ch.lead + cfg.Ncp + 1);
            Hh = nr_chest(Y, tx.dmrs, cfg);
            d  = cfg.dataSym;
            e  = e + sum(abs(Hh(:, :, :, d) - Ht(:, :, :, d)).^2, 'all');
            p  = p + sum(abs(Ht(:, :, :, d)).^2, 'all');
        end
        nmse(c, i) = 10*log10(e/p);
    end
end
fprintf('Channel estimation NMSE [dB] over data REs (%d slots per point)\n', T);
fprintf('  %-28s |', 'case'); fprintf(' %5d dB |', snr); fprintf('\n');
for c = 1:size(cases, 1)
    fprintf('  %-28s |', cases{c, 1}); fprintf(' %7.1f  |', nmse(c, :)); fprintf('\n');
end
for v = [120 500]
    fd = v/3.6 * 3.5e9 / 3e8;
    fprintf('  %3d km/h: fd = %.0f Hz, fd * slot = %.3f\n', v, fd, fd * 0.5e-3);
end

%% 2. One snapshot: frequency and time
cfg1 = nr_config('dmrsAdd', false);  cfg2 = nr_config('dmrsAdd', true);
rng(5);
tx = nr_slot_tx(cfg2, 'siso', 4, 0);
ch = struct('profile', 'TDLC300', 'speed', 500, 'NR', 1, 'lead', 50, 'cfo', 0, 'N0', 10^(-25/10));
[y, Ht] = tdl_mimo_channel(tx.x, cfg2, ch);
Y   = nr_ofdm_demod(y, cfg2, ch.lead + cfg2.Ncp + 1);
Hh2 = nr_chest(Y, tx.dmrs, cfg2);
Hh1 = nr_chest(Y, tx.dmrs .* reshape((1:14) == 3, 1, 14), cfg1);   % use only symbol 3

%% 3. Plot
figure('Name', 'Capstone S2', 'Position', [40 80 1500 460]);
subplot(1, 3, 1);
for c = 1:size(cases, 1)
    plot(snr, nmse(c, :), 'o-', 'LineWidth', 1.4); hold on;
end
plot(snr, -snr, 'w:'); hold off; grid on;
xlabel('SNR (dB)'); ylabel('NMSE (dB)'); title('DMRS LS estimate: NMSE over data REs');
legend([cases(:, 1); {'1/SNR'}], 'Location', 'southwest');
subplot(1, 3, 2);
plot(cfg2.kIdx, 20*log10(abs(Ht(:, 1, 1, 3))), 'w-', 'LineWidth', 1.4); hold on;
plot(cfg2.kIdx, 20*log10(abs(Hh2(:, 1, 1, 3))), '.', 'MarkerSize', 7); hold off;
grid on; xlabel('Subcarrier k'); ylabel('|H| (dB)');
title('Frequency: true vs estimate (TDL-C 300, 25 dB)');
legend('true', 'LS + interpolation', 'Location', 'south');
subplot(1, 3, 3);
k0 = 100;
plot(1:14, real(squeeze(Ht(k0, 1, 1, :))), 'w-o', 'LineWidth', 1.4); hold on;
plot(1:14, real(squeeze(Hh1(k0, 1, 1, :))), 's--', 'LineWidth', 1.3);
plot(1:14, real(squeeze(Hh2(k0, 1, 1, :))), 'd-', 'LineWidth', 1.3);
xline(3, ':'); xline(12, ':'); hold off; grid on;
xlabel('OFDM symbol'); ylabel('Re\{H\}');
title(sprintf('Time: one subcarrier, 500 km/h (f_d = %.0f Hz)', 500/3.6*3.5e9/3e8));
legend('true', '1 DMRS (hold)', '2 DMRS (interpolate)', 'Location', 'best');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_S2_channel_estimation.png'), 'Resolution', 150);
