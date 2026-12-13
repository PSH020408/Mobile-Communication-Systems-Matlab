%% P06_pss_sync.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 6 / 6 - PSS-based Synchronization in 5G NR (cross-correlation)
%
% Objective
%   Implement the cross-correlation synchronization of the lecture
%   (p.29-34): the base station periodically sends a known primary
%   synchronization signal (PSS); the terminal correlates the received
%   signal with each candidate and finds both the symbol timing and the
%   cell ID.
%
% Why this practice?
%   The CP-based method of Step 3 finds the symbol boundary but not which
%   cell is transmitting. A known sequence such as a Zadoff-Chu sequence
%   gives the timing and the cell ID together, which is why cellular
%   systems use it for initial access (lecture p.32).
%
% Theoretical background
%   - Zadoff-Chu: z_u(n) = exp(-j pi u n(n+1)/Nzc), constant amplitude,
%     ideal periodic autocorrelation, cross-correlation 1/sqrt(Nzc) between
%     roots (Nzc prime).
%   - Three roots (25, 29, 34) -> three cell IDs, mapped on 63 subcarriers
%     around DC as in LTE.
%   - Detection: (n_hat, u_hat) = argmax_{n,u} | sum_m r(n+m) p_u*(m) |
%   - The PSS occupies only 63 of N subcarriers (about 945 kHz), so its
%     correlation peak is about N/63 = 16 samples wide: noise moves the peak
%     by a few samples, which the CP (Step 1) easily absorbs.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(6);

%% 1. PSS candidates
N = 1024;  Ncp = 72;  P = N + Ncp;
roots = [25 29 34];
Nzc   = 63;
z = zeros(Nzc, 3);  Zf = zeros(N, 3);
for c = 1:3
    z(:, c) = zc_sequence(roots(c), Nzc);
    Zf(mod(-31:31, N) + 1, c) = z(:, c) * sqrt(N/Nzc);   % same energy as a data symbol
end
pssTime = ifft(Zf) * sqrt(N);                            % time-domain PSS (no CP)

%% 2. Zadoff-Chu correlation properties
acf = abs(ifft(fft(z(:, 1)) .* conj(fft(z(:, 1))))) / Nzc;          % periodic autocorrelation
ccf = abs(ifft(fft(z(:, 1)) .* conj(fft(z(:, 2))))) / Nzc;          % cross-correlation 25 vs 29
fprintf('Zadoff-Chu, Nzc = %d\n', Nzc);
fprintf('  |z_u(n)| = %.3f for all n (constant amplitude)\n', max(abs(z(:, 1))));
fprintf('  autocorrelation: peak %.3f, max side lobe %.1e\n', acf(1), max(acf(2:end)));
fprintf('  cross-correlation roots 25/29: %.3f at every lag (1/sqrt(Nzc) = %.3f)\n', ...
        mean(ccf), 1/sqrt(Nzc));

%% 3. Monte Carlo: timing and cell ID detection in AWGN
snrList = -30:2.5:-5;
trials  = 300;
halfLobe = round(N / Nzc / 2);                          % 8 samples
pOK = zeros(size(snrList));  pID = zeros(size(snrList));  rmsT = zeros(size(snrList));
for i = 1:numel(snrList)
    okT = 0;  okI = 0;  e2 = [];
    for t = 1:trials
        id = randi(3) - 1;
        X  = reshape(qam_mapper(info_source(N*3*2), 4), N, 3);
        X(:, 2) = Zf(:, id + 1);                         % [data, PSS, data]
        theta0 = randi([0 P-1]);
        r = awgn_channel([zeros(theta0, 1); ofdm_mod(X, Ncp); zeros(N, 1)], snrList(i));
        [nHat, idHat] = pss_detect(r, pssTime);
        err = nHat - (theta0 + P + Ncp + 1);
        okI = okI + (idHat == id);
        okT = okT + (idHat == id && abs(err) <= halfLobe);
        if idHat == id, e2(end+1) = err^2; end %#ok<AGROW>
    end
    pID(i) = okI / trials;  pOK(i) = okT / trials;  rmsT(i) = sqrt(mean(e2));
end
fprintf('\nAWGN, PSS cross-correlation (N = %d)\n', N);
fprintf('  SNR    | cell ID correct | ID + timing within +-%d | RMS timing error (ID correct)\n', halfLobe);
for i = 1:numel(snrList)
    fprintf('  %5.1f  |      %.2f       |          %.2f           |   %.1f samples\n', ...
            snrList(i), pID(i), pOK(i), rmsT(i));
end

%% 4. Example at -15 dB, cell ID 1
X = reshape(qam_mapper(info_source(N*3*2), 4), N, 3);  X(:, 2) = Zf(:, 2);
theta0 = 300;
r = awgn_channel([zeros(theta0, 1); ofdm_mod(X, Ncp); zeros(N, 1)], -15);
[nHat, idHat, C] = pss_detect(r, pssTime);
fprintf('\nExample (-15 dB): true start %d, ID 1 -> detected start %d, ID %d\n', ...
        theta0 + P + Ncp + 1, nHat, idHat);

%% 5. Plot
figure('Name', 'P06 PSS Sync', 'Position', [40 100 1450 450]);

subplot(1, 3, 1);
lag = 0:Nzc-1;
stem(lag, acf, 'filled', 'LineWidth', 1.2); hold on;
plot(lag, ccf, 'LineWidth', 1.4); hold off;
grid on; ylim([0 1.1]); xlim([0 Nzc-1]);
xlabel('Lag'); ylabel('|correlation| (normalized)');
title('Zadoff-Chu: autocorrelation vs cross-correlation');
legend('root 25 with itself', 'root 25 with root 29', 'Location', 'northeast');

subplot(1, 3, 2);
n = (1:size(C, 1)).';
plot(n, C, 'LineWidth', 1.1);
xline(theta0 + P + Ncp + 1, ':', 'PSS start', 'Color', [0.6 0.6 0.6]);
grid on; xlim([1 size(C, 1)]);
xlabel('Sample index n'); ylabel('|\Sigma r(n+m) p_u^*(m)| / N');
title('Received signal at -15 dB, cell ID 1');
legend('ID 0 (root 25)', 'ID 1 (root 29)', 'ID 2 (root 34)', 'Location', 'northeast');

subplot(1, 3, 3);
plot(snrList, pID, 'o-', 'LineWidth', 1.4); hold on;
plot(snrList, pOK, 's-', 'LineWidth', 1.4); hold off;
grid on; ylim([0 1.05]);
xlabel('SNR (dB)'); ylabel('Probability');
title('Detection in AWGN');
legend('cell ID correct', sprintf('cell ID + timing within \\pm%d', halfLobe), 'Location', 'southeast');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P06_pss_sync.png'), 'Resolution', 150);
