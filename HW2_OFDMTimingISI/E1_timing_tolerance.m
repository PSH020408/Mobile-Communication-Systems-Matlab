%% E1_timing_tolerance.m
% Author : PARK, SEHO
% Task   : Homework 2 - Extension 1 (how much timing error can a link tolerate?)
%
% Objective
%   Sweep the timing offset continuously instead of a few values and plot
%   the SIR after compensation + equalization for four cases: ideal / 6-tap
%   channel, with / without CP. Combine it with Homework 1: the SIR needed
%   for SER = 1e-3 tells how wide the usable timing window is for QPSK,
%   16-QAM and 64-QAM.
%
% Why this extension?
%   A synchronizer (Part 4) never hits tau = 0 exactly. The usable window
%   [tau_min, tau_max] is the specification the synchronizer must meet, and
%   it shrinks with the delay spread of the channel and with the modulation
%   order.
%
% Theoretical background (ideal channel)
%   e = number of window samples outside the protected range
%   a = (N - e)/N,  SIR = a^2 / (1 - a^2)     (Part 4, Step 1)
%   protected range: [-Ncp, 0] (ideal), [-(Ncp - L + 1), 0] (L-tap channel)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'HW1_ModulationSER'));

%% 1. Sweep
N = 128;  Ncp = 32;
ch6  = 10.^(-[0 1 9 10 15 20]/10);
tau  = -48:16;
cases = {'ideal, CP off', 0, 1; 'ideal, CP 32', Ncp, 1; '6-tap, CP off', 0, ch6; '6-tap, CP 32', Ncp, ch6};
sir = zeros(size(cases, 1), numel(tau));
for c = 1:size(cases, 1)
    for i = 1:numel(tau)
        r = ofdm_offset_lab(struct('Ncp', cases{c, 2}, 'ch', cases{c, 3}, 'offset', tau(i), ...
                                   'comp', true, 'eq', true, 'nBlk', 20, 'seed', 7));
        sir(c, i) = min(r.sirDb, 80);                 % 80 dB = "perfect" for display
    end
end
eTh = @(t, ncp, L) max(t, 0) + max(-t - (ncp - L + 1), 0);
th  = @(e) 10*log10(((N - e)/N).^2 ./ max(1 - ((N - e)/N).^2, 1e-8));
thIdeal = min(th(eTh(tau, Ncp, 1)), 80);
thNoCp  = min(th(abs(tau)), 80);

%% 2. Usable timing window per modulation (SER 1e-3 in AWGN from Homework 1)
M = [4 16 64];  names = {'QPSK', '16-QAM', '64-QAM'};
need = arrayfun(@(m) fzero(@(x) log10(ser_theory(m, x)) + 3, [0 40]), M);
fprintf('Usable timing window: SIR (ISI + ICI only) >= SNR needed for SER 1e-3\n');
fprintf('  modulation (needs) | ideal CP off | ideal CP 32 | 6-tap CP off | 6-tap CP 32\n');
for m = 1:numel(M)
    fprintf('  %-6s (%5.1f dB)   |', names{m}, need(m));
    for c = 1:size(cases, 1)
        ok = tau(sir(c, :) >= need(m));
        if isempty(ok), fprintf('   none      |');
        else, fprintf(' [%3d,%3d] %2d |', min(ok), max(ok), numel(ok)); end
    end
    fprintf('\n');
end
fprintf('max |sim - theory| for the ideal-channel cases: %.2f dB (CP off), %.2f dB (CP 32)\n', ...
        max(abs(sir(1, :) - thNoCp)), max(abs(sir(2, :) - thIdeal)));

%% 3. Plot
figure('Name', 'HW2 E1 Timing tolerance', 'Position', [60 100 900 480]);
for c = 1:size(cases, 1)
    plot(tau, sir(c, :), 'o-', 'LineWidth', 1.3, 'MarkerSize', 4); hold on;
end
plot(tau, thNoCp, 'w:', 'LineWidth', 1.0);
plot(tau, thIdeal, 'w--', 'LineWidth', 1.0);
for m = 1:numel(M)
    yline(need(m), ':', sprintf('%s @ SER 10^{-3}', names{m}), 'Color', [0.6 0.6 0.6], ...
          'LabelHorizontalAlignment', 'left');
end
xline(-Ncp, ':', '-N_{cp}', 'Color', [0.5 0.5 0.5]);
xline(-(Ncp - 5), ':', '-(N_{cp}-L+1)', 'Color', [0.5 0.5 0.5], 'LabelVerticalAlignment', 'bottom');
hold off; grid on; ylim([0 85]); xlim([tau(1) tau(end)]);
xlabel('Timing offset \tau (samples)'); ylabel('SIR after comp. + eq. (dB)');
title('Timing tolerance of OFDM (N = 128), 80 dB = error-free');
legend([cases(:, 1); {'theory, CP off'; 'theory, CP 32'}], 'Location', 'northeastoutside');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_E1_timing_tolerance.png'), 'Resolution', 150);
