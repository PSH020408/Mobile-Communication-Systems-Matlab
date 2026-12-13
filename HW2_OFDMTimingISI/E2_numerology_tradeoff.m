%% E2_numerology_tradeoff.m
% Author : PARK, SEHO
% Task   : Homework 2 - Extension 2 (why 5G NR has several subcarrier spacings)
%
% Objective
%   Homework 2 showed that the CP must be longer than the channel delay
%   spread. In 5G NR the CP is a fixed fraction of the symbol, so a larger
%   subcarrier spacing (SCS) gives a SHORTER CP (more ISI) but also a shorter
%   symbol, which suffers less from Doppler (less ICI). Simulate the total
%   SIR (ISI + ICI) of one OFDM symbol versus SCS for three scenarios and
%   find the best numerology for each.
%
% Why this extension?
%   This is exactly the trade-off behind NR numerology mu (SCS = 15 * 2^mu kHz):
%   15/30 kHz for wide-area sub-6 GHz, 60/120 kHz for mmWave small cells.
%
% Model
%   - N = 256 subcarriers, fs = N * SCS, normal CP = 144/2048 of the
%     symbol (NR ratio, ~7 %): Tcp = 4.69 us / 2^mu.
%   - Exponential power delay profile with rms delay spread tau_rms,
%     sampled at Ts = 1/fs. Every tap fades independently (Jakes, fd).
%   - Two consecutive symbols are sent; the second one is received with
%     perfect timing and equalized with the channel averaged over its own
%     FFT window (genie estimate). What is left is ISI (delays > CP) and ICI
%     (channel changing inside the symbol).
%   - Doppler ICI upper bound (Li & Cimini, small fd T):
%       P_ICI <= (2 pi fd / SCS)^2 / 12   ->  SIR_D >= 12 / (2 pi fd / SCS)^2
%   - Power of the delay profile beyond the CP: a pessimistic ISI indicator
%     (only part of that power really turns into interference).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part2_WirelessChannel', 'Step06_Doppler'));
rng(212);

%% 1. Numerologies and scenarios
mu  = 0:3;
scs = 15e3 * 2.^mu;
N   = 256;  Ncp = round(N * 144/2048);
fprintf('NR numerologies (normal CP)\n');
fprintf('  mu | SCS [kHz] | symbol [us] | CP [us] | slot [ms]\n');
for i = 1:numel(mu)
    fprintf('  %d  |   %4.0f    |   %6.2f    |  %5.2f  |  %5.4f\n', mu(i), scs(i)/1e3, ...
            1e6/scs(i), 1e6*Ncp/(N*scs(i)), 1/2^mu(i));
end
sc = struct('name', {'Urban macro: 3.5 GHz, 120 km/h, DS 300 ns', ...
                     'High-speed rural: 3.5 GHz, 500 km/h, DS 1000 ns', ...
                     'mmWave small cell: 28 GHz, 60 km/h, DS 50 ns'}, ...
            'fc', {3.5e9, 3.5e9, 28e9}, 'v', {120, 500, 60}, 'ds', {300e-9, 1000e-9, 50e-9});
trials = 100;

%% 2. Simulation
sir = zeros(numel(sc), numel(scs));  sirD = sir;  sirI = sir;
for s = 1:numel(sc)
    fd = sc(s).v/3.6 * sc(s).fc / 3e8;
    for i = 1:numel(scs)
        fs = N * scs(i);  Ts = 1/fs;
        L  = max(1, ceil(6 * sc(s).ds / Ts));
        P  = exp(-(0:L-1) * Ts / sc(s).ds);  P = P / sum(P);
        Ls = N + Ncp;
        len = 2*Ls + L;
        t  = (0:len-1) / fs;
        k  = (0:N-1).';
        sigP = 0;  intP = 0;
        for tr = 1:trials
            X  = ((2*randi([0 1], N, 2) - 1) + 1j*(2*randi([0 1], N, 2) - 1)) / sqrt(2);
            x1 = ifft(X(:, 1)) * sqrt(N);  x2 = ifft(X(:, 2)) * sqrt(N);
            tx = [x1(end-Ncp+1:end); x1; x2(end-Ncp+1:end); x2; zeros(L, 1)];
            y  = zeros(len, 1);
            gAvg = zeros(L, 1);
            win = Ls + Ncp + (1:N);                        % FFT window of symbol 2
            for l = 1:L
                g  = sqrt(P(l)) * jakes_fading(fd, t(:), 32);
                y(l:end) = y(l:end) + g(l:end) .* tx(1:end-l+1);
                gAvg(l) = mean(g(win));
            end
            Y  = fft(y(win)) / sqrt(N);
            H  = fft(gAvg, N);
            sigP = sigP + sum(abs(H .* X(:, 2)).^2);
            intP = intP + sum(abs(Y - H .* X(:, 2)).^2);
        end
        sir(s, i)  = 10*log10(sigP / intP);
        sirD(s, i) = 10*log10(12 / (2*pi*fd/scs(i))^2);
        sirI(s, i) = -10*log10(sum(P((0:L-1)*Ts > Ncp*Ts)) + 1e-12);   % power beyond the CP
    end
end

%% 3. Print
fprintf('\nSIR (ISI + ICI) after ideal one-tap equalization [dB]\n');
fprintf('  %-48s |', 'scenario');  fprintf(' %5.0f kHz |', scs/1e3);  fprintf(' best\n');
for s = 1:numel(sc)
    fprintf('  %-48s |', sc(s).name);  fprintf('  %6.1f   |', sir(s, :));
    [~, b] = max(sir(s, :));  fprintf(' %d kHz\n', scs(b)/1e3);
end
fprintf('\n  Doppler-only lower bound on SIR, 12/(2 pi fd/SCS)^2 [dB]:\n');
for s = 1:numel(sc)
    fprintf('  %-48s |', sc(s).name);  fprintf('  %6.1f   |', sirD(s, :));  fprintf('\n');
end
fprintf('  Power outside the CP, -10log10 [dB] (ISI indicator):\n');
for s = 1:numel(sc)
    fprintf('  %-48s |', sc(s).name);  fprintf('  %6.1f   |', min(sirI(s, :), 120));  fprintf('\n');
end

%% 4. Plot
figure('Name', 'HW2 E2 Numerology trade-off', 'Position', [60 100 1000 480]);
cl = lines(numel(sc));
for s = 1:numel(sc)
    semilogx(scs/1e3, sir(s, :), 'o-', 'Color', cl(s, :), 'LineWidth', 1.6, 'MarkerSize', 7); hold on;
end
for s = 1:numel(sc)
    semilogx(scs/1e3, min(sirD(s, :), 70), ':', 'Color', cl(s, :), 'LineWidth', 1.1, 'HandleVisibility', 'off');
    semilogx(scs/1e3, min(sirI(s, :), 70), '--', 'Color', cl(s, :), 'LineWidth', 1.1, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([0 70]); xlim([12 150]);
set(gca, 'XTick', scs/1e3);
xlabel('Subcarrier spacing (kHz)   [NR \mu = 0, 1, 2, 3]'); ylabel('SIR (dB)');
title({'Numerology trade-off', 'solid: sim, dotted: Doppler-only bound, dashed: power beyond CP (pessimistic)'});
legend({sc.name}, 'Location', 'southoutside');

%% 5. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_E2_numerology_tradeoff.png'), 'Resolution', 150);
