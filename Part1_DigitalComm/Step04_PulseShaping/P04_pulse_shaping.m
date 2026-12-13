%% P04_pulse_shaping.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 4 / 9 - Pulse Shaping (Rectangular vs Root-Raised Cosine)
%
% Objective
%   Turn the QAM symbols of Step 3 into a continuous-time baseband waveform,
%   and compare a rectangular pulse with a root-raised cosine (RRC) pulse
%   in terms of bandwidth and inter-symbol interference (ISI).
%
% Why this practice?
%   Symbols are only numbers; the DAC needs a waveform. The pulse shape
%   decides how much spectrum the signal occupies. A rectangular pulse is
%   simple but needs infinite bandwidth, and band-limiting it causes ISI.
%   The RRC pulse keeps the spectrum within (1+alpha)/(2T) and, combined
%   with the matched RRC filter at the receiver, gives zero ISI.
%
% Theoretical background
%   - Transmitted signal: x(t) = sum_n s[n] h(t - nT).
%   - Rectangular pulse: H(f) ~ sinc(fT) -> side lobes decay only as 1/f.
%   - Raised cosine (RC): band-limited to |f| <= (1+alpha)/(2T) and
%     p(nT) = 0 for n ~= 0 (Nyquist ISI criterion).
%   - Root-raised cosine: |H_RRC(f)| = sqrt(|H_RC(f)|), so
%     RRC (Tx) * RRC (Rx, matched filter) = RC  -> zero ISI at the
%     receiver, while each filter alone is not ISI-free.
%   - alpha (roll-off) trades bandwidth (1+alpha)/T for faster time-domain
%     decay of the pulse.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Parameters
sps       = 8;                  % samples per symbol
span      = 10;                 % pulse length in symbols
alphaList = [0 0.25 0.5 1];     % roll-off factors to compare
alpha     = 0.25;               % roll-off used for the main comparison
M         = 16;                 % 16-QAM symbols from Step 3

%% 2. RRC pulse: own implementation vs toolbox rcosdesign
fprintf('alpha | max |h_own - h_rcosdesign|\n');
fprintf('------+---------------------------\n');
H = zeros(span*sps + 1, numel(alphaList));
for i = 1:numel(alphaList)
    H(:,i) = rrc_pulse(alphaList(i), span, sps);
    h_tb   = rcosdesign(alphaList(i), span, sps, 'sqrt').';
    fprintf(' %.2f | %.2e\n', alphaList(i), max(abs(H(:,i) - h_tb)));
end

%% 3. Build the Tx symbol stream (Steps 1-3)
P = [1 1 0; 0 1 1; 1 0 1];
[G, ~]    = lbc_matrices(P);
bits      = info_source(3e4, 2026);
codedBits = channel_encoder(bits, G);
symbols   = qam_mapper(codedBits, M);              % 15000 symbols

%% 4. Pulse shaping: rectangular vs RRC
h_rect = ones(sps, 1) / sqrt(sps);                 % unit-energy rectangular pulse
h_rrc  = rrc_pulse(alpha, span, sps);

x_rect = pulse_shaper(symbols, h_rect, sps);
x_rrc  = pulse_shaper(symbols, h_rrc,  sps);

% Power spectral density (symbol rate = 1, so frequency axis is f*T)
Fs = sps;
[P_rect, f] = pwelch(x_rect, hann(1024), 512, 1024, Fs, 'centered');
[P_rrc,  ~] = pwelch(x_rrc,  hann(1024), 512, 1024, Fs, 'centered');

% 99% occupied bandwidth, in multiples of the symbol rate 1/T
bw_rect = obw(x_rect, Fs);
bw_rrc  = obw(x_rrc,  Fs);
fprintf('\n99%% occupied bandwidth (x symbol rate)\n');
fprintf('  Rectangular        : %.2f\n', bw_rect);
fprintf('  RRC (alpha = %.2f) : %.2f   (theory: absolute BW = 1 + alpha = %.2f)\n', ...
        alpha, bw_rrc, 1 + alpha);

%% 5. RRC * RRC = RC  ->  zero ISI at the sampling instants
rc     = conv(h_rrc, h_rrc);                       % Tx RRC followed by Rx RRC
cRC    = (numel(rc) + 1) / 2;                      % center index
cRRC   = (numel(h_rrc) + 1) / 2;
kRC    = [-(span-1):-1, 1:(span-1)];               % symbol offsets n ~= 0 (RC lasts +-span)
kRRC   = [-span/2:-1, 1:span/2];                   % RRC lasts only +-span/2
isiRC  = rc(cRC + kRC*sps)     / rc(cRC);          % RC samples at nT
isiRRC = h_rrc(cRRC + kRRC*sps) / h_rrc(cRRC);      % RRC alone at nT

fprintf('\nMax |p(nT)/p(0)|, n ~= 0\n');
fprintf('  RRC alone       : %.3f   (not ISI-free)\n', max(abs(isiRRC)));
fprintf('  RRC * RRC = RC  : %.4f  (~0, small error from truncation)\n', max(abs(isiRC)));

%% 6. Plot
figure('Name', 'P04 Pulse Shaping', 'Position', [50 50 1200 800]);
t = (-span*sps/2 : span*sps/2).' / sps;

% (a) RRC impulse responses
subplot(2, 2, 1);
plot(t, H, 'LineWidth', 1.3);
xlim([-5 5]); grid on;
xlabel('t / T'); ylabel('h(t)');
title('RRC impulse response');
legend(compose('\\alpha = %.2f', alphaList), 'Location', 'northeast');

% (b) RRC frequency responses
subplot(2, 2, 2);
Nfft = 4096;
fH   = (-Nfft/2 : Nfft/2-1).' / Nfft * sps;
Hf   = abs(fftshift(fft(H, Nfft), 1));             % fft of every column
plot(fH, Hf ./ max(Hf), 'LineWidth', 1.3);
xline([-0.5 0.5], ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.2);
xlim([-1 1]); ylim([0 1.1]); grid on;
xlabel('f T'); ylabel('|H(f)| (normalized)');
title('RRC magnitude response (dotted: f = \pm 1/(2T))');
legend(compose('\\alpha = %.2f', alphaList), 'Location', 'south');

% (c) PSD: rectangular vs RRC
subplot(2, 2, 3);
plot(f, 10*log10(P_rect / max(P_rect)), 'LineWidth', 1.2); hold on;
plot(f, 10*log10(P_rrc  / max(P_rrc)),  'LineWidth', 1.2);
xline([-1 1] * (1 + alpha)/2, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.2); hold off;
ylim([-80 5]); grid on;
xlabel('f T'); ylabel('PSD (dB, normalized)');
title('PSD of 16-QAM waveform');
legend(sprintf('Rectangular (99%% BW %.1f/T)', bw_rect), ...
       sprintf('RRC, \\alpha = %.2f (99%% BW %.2f/T)', alpha, bw_rrc), '\pm(1+\alpha)/(2T)', ...
       'Location', 'south');

% (d) RRC alone vs RC = RRC*RRC, sampled at nT
subplot(2, 2, 4);
tRC = (-(numel(rc)-1)/2 : (numel(rc)-1)/2).' / sps;
plot(tRC, rc / rc(cRC), 'LineWidth', 1.3); hold on;
plot(t, h_rrc / h_rrc(cRRC), '--', 'LineWidth', 1.1);
n = -5:5;
stem(n, rc(cRC + n*sps) / rc(cRC), 'filled');
hold off;
xlim([-5 5]); grid on;
xlabel('t / T'); ylabel('normalized amplitude');
title(sprintf('Zero ISI: RC = RRC * RRC (\\alpha = %.2f)', alpha));
legend('RC (Tx RRC + Rx RRC)', 'RRC alone', 'RC at t = nT', 'Location', 'northeast');

%% 7. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P04_pulse_shaping.png'), 'Resolution', 150);
