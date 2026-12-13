%% P03_timing_estimation.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 3 / 6 - Symbol Timing Estimation with the Cyclic Prefix
%
% Objective
%   Estimate the OFDM symbol boundary blindly, using only the redundancy of
%   the cyclic prefix, with the minimum-difference metric of the lecture
%   and with the van de Beek ML metric. Measure how often the resulting FFT
%   window lands in the interference-free range of Step 1, and design a
%   timing back-off for the multipath channel.
%
% Why this practice?
%   The CP is a copy of the symbol tail, so the received signal is
%   correlated with itself N samples later - but only inside the CP. This
%   gives timing for free, without pilots (lecture p.26, p.35-36). With a
%   frequency offset or multipath, the choice of metric and of the final
%   FFT position decides whether the receiver works.
%
% Theoretical background
%   - Lecture metric:  theta_hat = argmin sum |r(k) - r(k+N)|^2
%     A CFO multiplies r(k+N) by e^{j2pi eps}, so the difference no longer
%     vanishes -> the metric degrades as |eps| grows.
%   - van de Beek ML:  theta_hat = argmax |gamma(theta)| - rho Phi(theta)
%     |gamma| is insensitive to the CFO phase.
%   - Multipath spreads the CP correlation over the channel memory; the
%     estimate tends to land late. Starting the FFT a few samples early
%     (back-off) keeps it inside the safe range [L-1-Ncp, 0] of Step 1.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(3);

%% 1. Settings
N = 1024;  Ncp = 72;  P = N + Ncp;  fs = 15.36e6;  M = 4;
S = 8;                                   % symbols used for one estimate
[tauV, PdB] = pdp_model('VehA');
Lch = numel(multipath_fir(tauV, ones(size(tauV)), fs, 2));
safe = {[-Ncp 0], [Lch-1-Ncp 0]};        % AWGN, VehA (Step 1)
backoff = [0 round(Ncp/4)];              % FFT start: estimate - backoff

%% 2. One example: metrics around the true CP start (VehA, 15 dB, eps = 0.3)
hc = multipath_fir(tauV, multipath_taps(PdB), fs, 2);
[r, th0ex] = rx_burst(N, Ncp, S, M, hc, 0.3, 15);
[Lam, ~, Dm] = cp_sync_metric(r, N, Ncp, 10^(15/10));
[LamF, ph] = fold_metric(Lam, P, S);
DF = fold_metric(Dm, P, S);
[~, iML] = max(LamF);  [~, iMD] = min(DF);
fprintf('Example (VehA, 15 dB, eps = 0.3): true CP start %d, ML %d, min-difference %d\n', ...
        th0ex + 1, iML, iMD);

%% 3. Monte Carlo: timing error and safe-window probability
snrList = 0:5:30;
trials  = 300;
chName  = {'AWGN', 'VehA'};
eRMS  = zeros(2, 2, numel(snrList));         % [channel, estimator, snr]
eRMS0 = zeros(1, numel(snrList));            % min-difference, AWGN, no CFO
pSafe = zeros(2, 2, numel(snrList));         % [channel, backoff,  snr] for ML
errML = cell(2, 1);
for c = 1:2
    for i = 1:numel(snrList)
        e = zeros(trials, 2);
        for t = 1:trials
            if c == 1, h = 1; else, h = multipath_fir(tauV, multipath_taps(PdB), fs, 2); end
            cfo = rand - 0.5;
            [r, th0] = rx_burst(N, Ncp, S, M, h, cfo, snrList(i));
            [Lam, ~, Dm] = cp_sync_metric(r, N, Ncp, 10^(snrList(i)/10));
            [~, a] = max(fold_metric(Lam, P, S));
            [~, b] = min(fold_metric(Dm, P, S));
            e(t, :) = mod([a b] - (th0 + 1) + P/2, P) - P/2;     % wrapped error
        end
        eRMS(c, :, i) = sqrt(mean(e.^2, 1));
        if c == 1                                                % lecture metric without CFO
            e0 = zeros(trials, 1);
            for t = 1:trials
                [r, th0] = rx_burst(N, Ncp, S, M, 1, 0, snrList(i));
                [~, ~, Dm] = cp_sync_metric(r, N, Ncp, 10^(snrList(i)/10));
                [~, b] = min(fold_metric(Dm, P, S));
                e0(t) = mod(b - (th0 + 1) + P/2, P) - P/2;
            end
            eRMS0(i) = sqrt(mean(e0.^2));
        end
        for b = 1:2
            dlt = e(:, 1) - backoff(b);                          % FFT offset delta
            pSafe(c, b, i) = mean(dlt >= safe{c}(1) & dlt <= safe{c}(2));
        end
        if snrList(i) == 20, errML{c} = e(:, 1); end
    end
end
fprintf('\nRMS timing error [samples] (random eps in [-0.5, 0.5])\n');
fprintf('  SNR  | AWGN ML | AWGN min-diff | AWGN min-diff, eps = 0 | VehA ML | VehA min-diff\n');
for i = 1:numel(snrList)
    fprintf('  %2d dB | %6.1f  |   %6.1f      |        %6.1f          | %6.1f  |   %6.1f\n', snrList(i), ...
            eRMS(1,1,i), eRMS(1,2,i), eRMS0(i), eRMS(2,1,i), eRMS(2,2,i));
end
fprintf('\nP(FFT window in the interference-free range), ML estimator\n');
fprintf('  SNR  | AWGN no back-off | VehA no back-off | VehA back-off %d\n', backoff(2));
for i = 1:numel(snrList)
    fprintf('  %2d dB |      %.2f        |      %.2f        |     %.2f\n', snrList(i), ...
            pSafe(1,1,i), pSafe(2,1,i), pSafe(2,2,i));
end
fprintf('  VehA at 20 dB: ML error mean %+.1f samples (late = positive)\n', mean(errML{2}));

%% 4. Plot
figure('Name', 'P03 Timing Estimation', 'Position', [40 60 1300 800]);

% (a) metrics around the true start
subplot(2, 2, 1);
yyaxis left
plot(ph - (th0ex + 1), LamF / max(abs(LamF)), 'LineWidth', 1.3); ylabel('ML metric \Lambda (norm.)');
yyaxis right
plot(ph - (th0ex + 1), DF / max(DF), 'LineWidth', 1.3); ylabel('min-difference D (norm.)');
xline(0, ':', 'true start', 'Color', [0.6 0.6 0.6]);
grid on; xlim([-300 300]);
xlabel('Candidate start - true start (samples)');
title('VehA, 15 dB, \epsilon = 0.3: ML peaks, D loses its dip');

% (b) RMS error
subplot(2, 2, 2);
semilogy(snrList, squeeze(eRMS(1,1,:)), 'o-', 'LineWidth', 1.3); hold on;
semilogy(snrList, squeeze(eRMS(1,2,:)), 's--', 'LineWidth', 1.3);
semilogy(snrList, squeeze(eRMS(2,1,:)), 'o-', 'LineWidth', 1.3);
semilogy(snrList, squeeze(eRMS(2,2,:)), 's--', 'LineWidth', 1.3);
semilogy(snrList, max(eRMS0, 1e-2), 'd:', 'LineWidth', 1.3); hold off;
grid on; xlabel('SNR (dB)'); ylabel('RMS timing error (samples)');
title(sprintf('%d symbols per estimate, random CFO', S));
legend('AWGN, ML', 'AWGN, min-difference', 'VehA, ML', 'VehA, min-difference', ...
       'AWGN, min-difference, no CFO', 'Location', 'east');

% (c) error histogram in VehA vs safe range
subplot(2, 2, 3);
histogram(errML{2}, -60:2:60, 'Normalization', 'probability'); hold on;
xline(safe{2}, '--', {'safe min', 'safe max'}, 'Color', [0.6 0.6 0.6]);
xline(safe{2} + backoff(2), ':', 'Color', [1 0.5 0.2]);
hold off; grid on;
xlabel('ML timing error (samples)'); ylabel('Probability');
title(sprintf('VehA, 20 dB: back-off %d shifts the window into the safe range', backoff(2)));

% (d) probability of an interference-free window
subplot(2, 2, 4);
plot(snrList, squeeze(pSafe(1,1,:)), 'o-', 'LineWidth', 1.3); hold on;
plot(snrList, squeeze(pSafe(2,1,:)), 's-', 'LineWidth', 1.3);
plot(snrList, squeeze(pSafe(2,2,:)), 'd-', 'LineWidth', 1.3); hold off;
grid on; ylim([0 1.05]);
xlabel('SNR (dB)'); ylabel('P(no ISI / ICI)');
title('FFT window inside the safe range');
legend('AWGN', 'VehA, no back-off', sprintf('VehA, back-off %d', backoff(2)), 'Location', 'southeast');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P03_timing_estimation.png'), 'Resolution', 150);

%% Local function
function [r, theta0] = rx_burst(N, Ncp, S, M, hc, cfo, snrDb)
% One received burst of S+2 OFDM symbols: random delay theta0 (unknown to
% the receiver), channel hc, carrier frequency offset cfo, AWGN.
    P = N + Ncp;
    X = reshape(qam_mapper(info_source(N*(S+2)*log2(M)), M), N, S+2);
    x = conv(ofdm_mod(X, Ncp), hc);
    theta0 = randi([0 P-1]);
    y = [zeros(theta0, 1); x; zeros(P, 1)];
    y = apply_cfo(y, cfo, N);
    r = awgn_channel(y, snrDb);                  % unit signal power -> SNR per sample
end
