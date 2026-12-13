%% P04_isi_without_cp.m
% Author : PARK, SEHO
% Part   : Part 3. OFDM
% Step   : 4 / 5 - ISI and ICI in a Multipath Channel without Cyclic Prefix
%
% Objective
%   Reproduce the two-tap example of the lecture, where the previous OFDM
%   symbol leaks into the FFT window, and show that the damage is not only
%   ISI but also inter-carrier interference (ICI). Then measure how the
%   interference disappears as the cyclic prefix grows.
%
% Why this practice?
%   OFDM symbols are long, but not infinitely long: a delayed path still
%   drags the end of the previous symbol into the current FFT window
%   (lecture p.26-33). Seeing ICI appear on subcarriers that carried no
%   data makes clear why the CP is not optional.
%
% Theoretical background (lecture p.29-33)
%   - Previous symbol: X_{-1,0} = -1, current: X_{0,0} = 1, only subcarrier 0.
%   - h(t) = 0.5 delta(t) + 0.5 delta(t - 0.1 Ts)
%   - In the FFT window, the second path still carries the old symbol for
%     0.1 Ts, so y0(t) is a rectangle of length Ts' = 0.9 Ts.
%   - FFT output: |Y_{0,k}| = Ts' |sinc(k Ts'/Ts)| -> non-zero for k ~= 0 (ICI)
%     Discrete (N samples, delay D): |Y_k| = |sin(pi k N'/N) / sin(pi k/N)|,
%     N' = N - D.
%   - With Ncp >= D the window only sees the current symbol: no ISI, no ICI.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
rng(4);

%% 1. Lecture example: two-tap channel, one subcarrier, no CP
N  = 100;                        % FFT size (so that 0.1 Ts = 10 samples)
D  = 0.1 * N;                    % delay of the second path
h2 = zeros(D+1, 1);  h2(1) = 0.5;  h2(D+1) = 0.5;

X = zeros(N, 2);  X(1, 1) = -1;  X(1, 2) = 1;     % X_{-1,0} = -1, X_{0,0} = 1
% (unnormalized IFFT so that x(t) = +-1 as on the slide)
results = cell(1, 2);
for useCP = [0 1]
    Ncp = useCP * 16;
    x = ofdm_mod(X, Ncp) * sqrt(N);                  % x_{-1}(t) = -1, x_0(t) = +1
    y = conv(x, h2);
    Y = ofdm_demod(y, N, Ncp, 2) * sqrt(N);          % plain FFT (sum, as on the slide)
    results{useCP + 1} = Y(:, 2);
end
k  = (0:N-1).';
Np = N - D;
Yth = abs(sin(pi*k*Np/N) ./ sin(pi*k/N));  Yth(1) = Np;
fprintf('Two-tap example, N = %d, delay = %d samples (0.1 Ts)\n', N, D);
fprintf('  no CP : |Y_0| = %.1f (theory N'' = %d), max ICI |Y_k|, k~=0 = %.2f (theory %.2f)\n', ...
        abs(results{1}(1)), Np, max(abs(results{1}(2:end))), max(Yth(2:end)));
fprintf('          max |sim - theory| = %.1e\n', max(abs(abs(results{1}) - Yth)));
fprintf('  CP 16 : |Y_0| = %.1f, max |Y_k|, k~=0 = %.1e  -> no ICI\n', ...
        abs(results{2}(1)), max(abs(results{2}(2:end))));

%% 2. Random 16-QAM OFDM over Vehicular A (LTE-like numerology)
N    = 1024;                     % subcarriers, spacing 15 kHz
fs   = 15.36e6;                  % sampling rate
M    = 16;  S = 20;
[tau, PdB] = pdp_model('VehA');
hc   = multipath_fir(tau, multipath_taps(PdB), fs, 2);     % short pre-cursor (2 samples)
Lch  = numel(hc);
fprintf('\nVehA at %.2f MHz: channel length L = %d samples (%.2f us)\n', fs/1e6, Lch, Lch/fs*1e6);

[sir0,  Y0,  X0,  H0]  = ofdm_sir(hc, N, 0,  S, M);
[sir72, Y72, X72, H72] = ofdm_sir(hc, N, 72, S, M);
fprintf('  no CP        : SIR = %5.1f dB\n', sir0);
fprintf('  CP 72 (4.7us): SIR = %5.1f dB  (numerical precision)\n', sir72);

%% 3. SIR vs CP length (average over channel realizations)
NcpList = 0:4:80;
numReal = 20;
sir = zeros(size(NcpList));
Lavg = 0;
for i = 1:numel(NcpList)
    num = 0;  den = 0;
    for r = 1:numReal
        rng(100 + r);                                   % same channels for every CP length
        h = multipath_fir(tau, multipath_taps(PdB), fs, 2);
        [~, Y, X, H] = ofdm_sir(h, N, NcpList(i), 4, M);
        num = num + sum(abs(H .* X(:, 2:end)).^2, 'all');
        den = den + sum(abs(Y(:, 2:end) - H .* X(:, 2:end)).^2, 'all');
        Lavg = numel(h);
    end
    sir(i) = 10*log10(num / max(den, realmin));
end
fprintf('\nAverage SIR vs CP length (channel memory L-1 = %d samples)\n', Lavg - 1);
for c = [0 8 16 24 32 40 48]
    fprintf('  Ncp = %2d : %6.1f dB\n', c, sir(NcpList == c));
end

%% 4. Plot
figure('Name', 'P04 ISI without CP', 'Position', [40 60 1300 800]);

% (a) lecture example: FFT output without and with CP
subplot(2, 2, 1);
kk = 0:20;
stem(kk, abs(results{1}(kk+1)), 'filled', 'LineWidth', 1.3); hold on;
plot(kk, Yth(kk+1), 'r--', 'LineWidth', 1.2);
stem(kk + 0.25, abs(results{2}(kk+1)), 'LineWidth', 1.3); hold off;
grid on; xlim([-0.5 20.5]);
xlabel('Subcarrier k'); ylabel('|Y_{0,k}|');
title('Two-tap example (lecture p.29-33)');
legend('no CP: ISI + ICI', 'theory |sin(\pi kN''/N)/sin(\pi k/N)|', 'CP 16: only k = 0', ...
       'Location', 'northeast');

% (b)-(c) 16-QAM after one-tap equalization, without and with CP
for c = 1:2
    subplot(2, 2, 1 + c);
    if c == 1, Y = Y0; H = H0; s = sir0; tt = 'no CP';
    else,      Y = Y72; H = H72; s = sir72; tt = 'CP = 72 samples'; end
    Z = Y(:, 2:end) ./ H;                            % one-tap equalizer (Step 5)
    plot(real(Z(:)), imag(Z(:)), '.', 'MarkerSize', 3); hold on;
    plot(real(X0(:)), imag(X0(:)), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
    axis equal; grid on; xlim([-1.8 1.8]); ylim([-1.8 1.8]);
    xlabel('I'); ylabel('Q');
    title(sprintf('VehA, %s: SIR %.1f dB', tt, min(s, 300)));
end

% (d) SIR vs CP length
subplot(2, 2, 4);
plot(NcpList, min(sir, 300), 'o-', 'LineWidth', 1.4);
xline(Lavg - 1, ':', 'channel memory L - 1', 'Color', [0.6 0.6 0.6]);
grid on;
xlabel('CP length N_{cp} (samples)'); ylabel('Signal-to-(ISI+ICI) (dB)');
title('Interference vanishes once N_{cp} \geq L - 1');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P04_isi_without_cp.png'), 'Resolution', 150);
