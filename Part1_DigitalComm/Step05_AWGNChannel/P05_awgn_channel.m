%% P05_awgn_channel.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 5 / 9 - Channel (Additive White Gaussian Noise)
%
% Objective
%   Model the channel as AWGN, set the noise level from Eb/N0, and check
%   that the generated noise has the intended statistics.
%
% Why this practice?
%   Every performance curve in communications is plotted against Eb/N0
%   (or SNR). Getting the noise scaling right is the most common source of
%   errors in link simulations: a wrong factor of 2, of log2(M), of the
%   code rate or of the oversampling ratio shifts the whole BER curve.
%   Here each conversion is computed and verified explicitly.
%
% Theoretical background
%   - AWGN model: y(t) = x(t) + n(t), n(t) white Gaussian with two-sided
%     PSD N0/2 per real dimension (complex baseband: E|n|^2 = N0).
%   - Eb : energy per information bit,  Es : energy per symbol.
%     Es = log2(M) * Rc * Eb   ->  Es/N0 = Eb/N0 + 10 log10(log2(M) Rc) [dB]
%   - Per-sample SNR of an oversampled waveform (sps samples per symbol):
%     signal power per sample = Es/sps, noise power per sample = N0
%     ->  SNR_sample = Es/N0 - 10 log10(sps) [dB]
%     (the matched filter in Step 6 recovers the full Es/N0)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Parameters
M       = 16;                   % 16-QAM (Step 3)
Rc      = 3/6;                  % (6,3) code rate (Step 2)
sps     = 8;                    % samples per symbol (Step 4)
span    = 10;
alpha   = 0.25;
EbN0_dB = [0 4 10 16 20];       % Eb/N0 values to inspect

%% 2. Conversion table: Eb/N0 -> Es/N0 -> per-sample SNR
EsN0_dB = ebn0_to_esn0(EbN0_dB, M, Rc);
SNRs_dB = EsN0_dB - 10*log10(sps);

fprintf('16-QAM, Rc = 1/2  ->  log2(M)*Rc = %g info bits/symbol (+%.2f dB)\n', ...
        log2(M)*Rc, 10*log10(log2(M)*Rc));
fprintf('Eb/N0 [dB] | Es/N0 [dB] | SNR per sample (sps=%d) [dB]\n', sps);
fprintf('-----------+------------+------------------------------\n');
for i = 1:numel(EbN0_dB)
    fprintf('   %5.1f   |   %5.2f    |   %6.2f\n', EbN0_dB(i), EsN0_dB(i), SNRs_dB(i));
end

%% 3. Transmit waveform (Steps 1-4)
P = [1 1 0; 0 1 1; 1 0 1];
[G, ~]    = lbc_matrices(P);
bits      = info_source(3e4, 2026);
codedBits = channel_encoder(bits, G);
symbols   = qam_mapper(codedBits, M);
h_rrc     = rrc_pulse(alpha, span, sps);
x         = pulse_shaper(symbols, h_rrc, sps);

%% 4. Noise statistics check (Eb/N0 = 10 dB)
rng(1);                                         % reproducible noise
idx10   = find(EbN0_dB == 10);
[y, N0] = awgn_channel(x, EsN0_dB(idx10));
n       = y - x;

fprintf('\nNoise check at Eb/N0 = 10 dB (Es/N0 = %.2f dB)\n', EsN0_dB(idx10));
fprintf('  target  N0           : %.5f\n', N0);
fprintf('  measured E|n|^2      : %.5f\n', mean(abs(n).^2));
fprintf('  measured var(Re), var(Im) : %.5f, %.5f  (target N0/2 = %.5f)\n', ...
        var(real(n)), var(imag(n)), N0/2);
fprintf('  measured mean        : %.1e %+.1ej\n', real(mean(n)), imag(mean(n)));

% measured per-sample SNR of the waveform
snr_meas = 10*log10(mean(abs(x).^2) / mean(abs(n).^2));
fprintf('  per-sample SNR       : %.2f dB (target %.2f dB)\n', snr_meas, SNRs_dB(idx10));

% cross-check: toolbox awgn() with the same per-sample SNR
y_tb = awgn(x, snr_meas, 'measured');
fprintf('  toolbox awgn() noise power : %.5f\n', mean(abs(y_tb - x).^2));

%% 5. Plot
figure('Name', 'P05 AWGN Channel', 'Position', [50 50 1300 780]);

% (a) noise histogram vs Gaussian PDF
subplot(2, 3, 1);
histogram(real(n), 80, 'Normalization', 'pdf'); hold on;
v = linspace(-4, 4, 400) * sqrt(N0/2);
plot(v, exp(-v.^2/N0) / sqrt(pi*N0), 'r', 'LineWidth', 1.5); hold off;
grid on; xlabel('Re\{n\}'); ylabel('PDF');
title('Noise (real part) vs N(0, N_0/2)');
legend('simulated', 'theory', 'Location', 'northeast');

% (b) time-domain waveform, clean vs noisy
subplot(2, 3, 2);
delay = span*sps/2;                              % filter delay in samples
k  = (1:20*sps) + delay;                         % 20 symbols
tt = (k - 1 - delay) / sps;
plot(tt, real(y(k)), 'Color', [0.6 0.6 0.6]); hold on;
plot(tt, real(x(k)), 'LineWidth', 1.5); hold off;
grid on; xlabel('t / T'); ylabel('In-phase amplitude');
title('Tx waveform: clean vs noisy (E_b/N_0 = 10 dB)');
legend('noisy', 'clean', 'Location', 'southoutside', 'Orientation', 'horizontal');

% (c) PSD: noise is white (flat over the whole sampled band)
subplot(2, 3, 3);
[Px, f] = pwelch(x, hann(1024), 512, 1024, sps, 'centered');
[Py, ~] = pwelch(y, hann(1024), 512, 1024, sps, 'centered');
plot(f, 10*log10(Py), 'Color', [0.6 0.6 0.6]); hold on;
plot(f, 10*log10(Px), 'LineWidth', 1.2); hold off;
grid on; xlabel('f T'); ylabel('PSD (dB/Hz)');
title('PSD: signal vs signal + white noise');
legend('x + n', 'x', 'Location', 'south');

% (d)-(f) symbol-level view: constellation + noise for three Eb/N0
showEb = [4 10 16];
for i = 1:3
    subplot(2, 3, 3 + i);
    Es_dB = ebn0_to_esn0(showEb(i), M, Rc);
    r = awgn_channel(symbols(1:3000), Es_dB);       % symbol-level (sps = 1)
    plot(real(r), imag(r), '.', 'MarkerSize', 4); hold on;
    plot(real(symbols), imag(symbols), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
    axis equal; grid on; xlim([-1.8 1.8]); ylim([-1.8 1.8]);
    xlabel('I'); ylabel('Q');
    title(sprintf('16-QAM + AWGN, E_b/N_0 = %d dB', showEb(i)));
end

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P05_awgn_channel.png'), 'Resolution', 150);
