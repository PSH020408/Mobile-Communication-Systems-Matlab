%% P01_timing_offset.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 1 / 6 - Timing Offset: cases A, B, C and the multipath channel
%
% Objective
%   Reproduce the three timing cases of the lecture, verify the derived
%   expressions (phase rotation inside the CP; attenuation (N - tau)/N plus
%   ICI and ISI outside it), and show how a multipath channel shrinks the
%   range of FFT start positions that are free of interference.
%
% Why this practice?
%   Finding where to start the FFT is the first job of an OFDM receiver.
%   The CP gives some tolerance, but only part of the CP is really "free":
%   the rest is consumed by the channel delay spread (lecture p.16-17).
%
% Theoretical background (lecture p.6-15)
%   - Case B (window starts delta samples early, inside the CP):
%       Y_p = X_p e^{j 2 pi p delta / N}   -> pure phase ramp, no ICI / ISI
%   - Case C (window starts tau samples late, AWGN):
%       Y_p = ((N - tau)/N) e^{j2pi p tau/N} X_p + ICI + ISI
%     The wanted power ((N-tau)/N)^2 plus the interference power add up to 1:
%       SIR = a^2 / (1 - a^2),  a = (N - tau)/N
%   - Multipath with memory L - 1 samples: interference-free only for
%       -(Ncp - (L - 1)) <= delta <= 0

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(1);

%% 1. Lecture cases with BPSK, N = 64, Ncp = 16, AWGN without noise
N = 64;  Ncp = 16;  S = 40;
X = 2*randi([0 1], N, S) - 1;                   % BPSK on every subcarrier
x = ofdm_mod(X, Ncp);
k = (0:N-1).';
s = 2:S-1;                                       % symbols with neighbours

cases  = {'A: ideal', 0; 'B: 8 early (inside CP)', -8; 'C: 6 late', 6};
Yc = cell(1, 3);
fprintf('Lecture cases, N = %d, Ncp = %d (BPSK, no noise)\n', N, Ncp);
for c = 1:3
    d  = cases{c, 2};
    Y  = ofdm_demod_offset(x, N, Ncp, S, d);
    R  = X .* exp(1j*2*pi*k*d/N);                % phase-ramped reference
    [sir, a] = timing_sir(Y(:, s), R(:, s));
    Yc{c} = Y(:, s);
    fprintf('  case %-24s : |a| = %.4f, SIR = %6.1f dB\n', cases{c, 1}, abs(a), min(sir, 300));
end
tau = 6;  aTh = (N - tau)/N;
fprintf('  case C theory: a = (N - tau)/N = %.4f, SIR = %.1f dB\n', aTh, 10*log10(aTh^2/(1 - aTh^2)));
Ycomp = Yc{2} .* exp(-1j*2*pi*k*(-8)/N);         % undo the phase ramp
fprintf('  case B after phase compensation: max |Y - X| = %.1e\n', max(abs(Ycomp - X(:, s)), [], 'all'));

%% 2. SIR vs timing offset, LTE numerology, AWGN and Vehicular A
N = 1024;  Ncp = 72;  fs = 15.36e6;  S = 6;  M = 16;
[tauV, PdB] = pdp_model('VehA');
dList = -110:2:40;
k = (0:N-1).';
numReal = 10;
sirA = zeros(size(dList));  sirV = zeros(size(dList));
Lch = 0;
for i = 1:numel(dList)
    d = dList(i);
    accA = [0 0];  accV = [0 0];
    for r = 1:numReal
        rng(10 + r);
        X  = reshape(qam_mapper(info_source(N*S*4), M), N, S);
        x  = ofdm_mod(X, Ncp);
        ph = exp(1j*2*pi*k*d/N);
        % AWGN (no channel)
        Y  = ofdm_demod_offset(x, N, Ncp, S, d);
        [~, a] = timing_sir(Y(:, 2:S-1), X(:, 2:S-1) .* ph);
        R  = a * X(:, 2:S-1) .* ph;
        accA = accA + [sum(abs(R).^2, 'all'), sum(abs(Y(:, 2:S-1) - R).^2, 'all')];
        % Vehicular A
        hc = multipath_fir(tauV, multipath_taps(PdB), fs, 2);  Lch = numel(hc);
        Y  = ofdm_demod_offset(conv(x, hc), N, Ncp, S, d);
        Rv = fft(hc, N) .* X(:, 2:S-1) .* ph;
        [~, a] = timing_sir(Y(:, 2:S-1), Rv);
        accV = accV + [sum(abs(a*Rv).^2, 'all'), sum(abs(Y(:, 2:S-1) - a*Rv).^2, 'all')];
    end
    sirA(i) = 10*log10(accA(1) / max(accA(2), realmin));
    sirV(i) = 10*log10(accV(1) / max(accV(2), realmin));
end

% AWGN theory
tauEff = max(dList, 0) + max(-dList - Ncp, 0);   % samples from a neighbouring symbol
aT  = (N - tauEff) / N;
sirT = 10*log10(aT.^2 ./ (1 - aT.^2));
fprintf('\nSIR vs timing offset, N = %d, Ncp = %d (16-QAM)\n', N, Ncp);
fprintf('  offset | AWGN sim | AWGN theory | VehA sim\n');
for d = [-100 -80 -72 -40 -28 -20 0 10 30]
    i = find(dList == d);
    fprintf('  %5d  | %6.1f   |  %6.1f     | %6.1f   dB\n', d, min(sirA(i), 300), ...
            min(sirT(i), 300), min(sirV(i), 300));
end
fprintf('  VehA channel memory L - 1 = %d -> interference-free range [%d, 0]\n', ...
        Lch - 1, Lch - 1 - Ncp);

%% 3. Plot
figure('Name', 'P01 Timing Offset', 'Position', [40 60 1300 800]);
ttl = {'Case A: ideal timing', 'Case B: 8 samples early (inside CP)', 'Case C: 6 samples late'};
kk  = repmat((0:63).', 1, numel(s));
for c = 1:3
    subplot(2, 2, c);
    scatter(real(Yc{c}(:)), imag(Yc{c}(:)), 40, kk(:), 'filled');
    colormap(gca, turbo); cb = colorbar; cb.Label.String = 'subcarrier p';
    axis equal; grid on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
    xlabel('I'); ylabel('Q'); title(ttl{c});
end

subplot(2, 2, 4);
plot(dList, min(sirT, 300), 'LineWidth', 1.5); hold on;
plot(dList, min(sirA, 300), 'o', 'LineWidth', 1.2);
plot(dList, min(sirV, 300), 's-', 'LineWidth', 1.2);
xline([-Ncp 0], ':', 'Color', [0.6 0.6 0.6]);
xline(Lch - 1 - Ncp, '--', 'VehA limit', 'Color', [0.6 0.6 0.6]);
hold off; grid on; ylim([0 320]);
xlabel('FFT window offset \delta (samples)'); ylabel('Signal-to-(ICI+ISI) (dB)');
title(sprintf('N = %d, N_{cp} = %d: safe range shrinks with delay spread', N, Ncp));
legend('AWGN theory', 'AWGN sim', 'Vehicular A sim', 'Location', 'south');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P01_timing_offset.png'), 'Resolution', 150);
