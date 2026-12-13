%% P06_matched_filter.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 6 / 9 - Matched Filter, Sampling and Eye Diagram
%
% Objective
%   Recover one sample per symbol from the noisy received waveform using
%   the RRC matched filter, and verify that (1) there is no ISI and
%   (2) the SNR at the sampling instant equals Es/N0.
%
% Why this practice?
%   The detector (Step 7) works on one complex number per symbol. How that
%   number is obtained matters: sampling the raw waveform keeps all the
%   out-of-band noise and suffers ISI, while the matched filter collects
%   the full symbol energy and removes ISI together with the Tx RRC.
%   The eye diagram makes ISI and timing sensitivity visible.
%
% Theoretical background
%   - Matched filter h_MF(t) = h*(-t) maximizes the output SNR, which
%     becomes Es/N0 for a unit-energy pulse.
%   - Tx RRC * Rx RRC = raised cosine -> satisfies the Nyquist criterion
%     p(nT) = 0 for n ~= 0 -> no ISI at the correct sampling instant.
%   - Eye diagram: overlay of the waveform over 2 symbol periods.
%     Eye opening (vertical)  -> noise/ISI margin
%     Eye width (horizontal)  -> tolerance to timing error
%   - EVM = sqrt( E|r - s|^2 / E|s|^2 ) measures the sample quality.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Parameters
M       = 16;
Rc      = 3/6;
sps     = 8;
span    = 10;
alpha   = 0.25;
EbN0_dB = 10;

%% 2. Transmitter (Steps 1-4)
P = [1 1 0; 0 1 1; 1 0 1];
[G, ~]    = lbc_matrices(P);
bits      = info_source(3e4, 2026);
codedBits = channel_encoder(bits, G);
s         = qam_mapper(codedBits, M);          % Tx symbols
N         = numel(s);
h         = rrc_pulse(alpha, span, sps);
x         = pulse_shaper(s, h, sps);

evm = @(r) 100 * sqrt(mean(abs(r - s).^2) / mean(abs(s).^2));   % anonymous function

%% 3. Noiseless check: matched filter removes ISI
r0 = rx_matched_filter(x, h, sps, N);

% without matched filter: sample the Tx waveform directly at t = nT
c     = (numel(h) + 1) / 2;                   % Tx delay + 1
x_nT  = x(c + (0:N-1).' * sps) / h(c);        % scale so that amplitude = s
fprintf('Noiseless EVM\n');
fprintf('  sampling Tx waveform (RRC only) : %6.2f %%  (ISI)\n', evm(x_nT));
fprintf('  matched filter (RRC * RRC)      : %6.2f %%  (residual: truncation)\n', evm(r0));

%% 4. Noisy case: SNR after the matched filter equals Es/N0
rng(1);
EsN0_dB = ebn0_to_esn0(EbN0_dB, M, Rc);
[y, N0] = awgn_channel(x, EsN0_dB);
[r, z, idx] = rx_matched_filter(y, h, sps, N);

y_nT = y(c + (0:N-1).' * sps) / h(c);          % no matched filter

snr_mf   = 10*log10(mean(abs(s).^2) / mean(abs(r    - s).^2));
snr_nomf = 10*log10(mean(abs(s).^2) / mean(abs(y_nT - s).^2));

fprintf('\nEb/N0 = %d dB  ->  Es/N0 = %.2f dB\n', EbN0_dB, EsN0_dB);
fprintf('  SNR at symbol samples, matched filter : %5.2f dB\n', snr_mf);
fprintf('  SNR at symbol samples, no filter      : %5.2f dB\n', snr_nomf);
fprintf('  -> matched-filter gain                : %5.2f dB\n', snr_mf - snr_nomf);

% cross-check with toolbox: filter + downsample with upfirdn
r_tb = upfirdn(y, h, 1, sps);
r_tb = r_tb(span + 1 : span + N);              % skip the total delay (span symbols)
fprintf('  max |r - r_upfirdn|                   : %.1e\n', max(abs(r - r_tb)));

%% 5. Timing offset sensitivity (noiseless)
offsets = -sps/2 : sps/2;
evmOff  = zeros(size(offsets));
for i = 1:numel(offsets)
    evmOff(i) = evm(rx_matched_filter(x, h, sps, N, offsets(i)));
end

%% 6. Plot
figure('Name', 'P06 Matched Filter', 'Position', [50 50 1300 780]);
tEye = (-sps:sps) / sps;                       % 2 symbol periods
K    = 300;                                    % number of traces
k    = (span + 1 : span + K).';                % skip the first symbols

% helper to build the eye matrix: each column is one trace
eyeOf = @(w, centers) real(w(centers.' + (-sps:sps).'));

% (a) eye: Tx waveform only (RRC is not a Nyquist pulse)
subplot(2, 3, 1);
plot(tEye, eyeOf(x / h(c), c + (k-1)*sps), 'Color', [0.2 0.6 1 0.25]);
grid on; xlabel('t / T'); ylabel('In-phase');
title('Eye: Tx RRC only (ISI)'); ylim([-1.6 1.6]);

% (b) eye: after matched filter, no noise
subplot(2, 3, 2);
[~, z0, idx0] = rx_matched_filter(x, h, sps, N);
plot(tEye, eyeOf(z0, idx0(k)), 'Color', [0.2 0.6 1 0.25]);
grid on; xlabel('t / T'); ylabel('In-phase');
title('Eye: Tx RRC + Rx RRC (no ISI)'); ylim([-1.6 1.6]);

% (c) eye: after matched filter, with noise (Eb/N0 = 20 dB so the eye is visible)
subplot(2, 3, 3);
y20 = awgn_channel(x, ebn0_to_esn0(20, M, Rc));
[~, z20, idx20] = rx_matched_filter(y20, h, sps, N);
plot(tEye, eyeOf(z20, idx20(k)), 'Color', [0.2 0.6 1 0.25]);
grid on; xlabel('t / T'); ylabel('In-phase');
title('Eye: matched filter, E_b/N_0 = 20 dB'); ylim([-1.6 1.6]);

% (d) constellation without matched filter
subplot(2, 3, 4);
plot(real(y_nT(1:3000)), imag(y_nT(1:3000)), '.', 'MarkerSize', 4); hold on;
plot(real(s), imag(s), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
axis equal; grid on; xlim([-2 2]); ylim([-2 2]);
xlabel('I'); ylabel('Q');
title(sprintf('No matched filter (SNR %.1f dB)', snr_nomf));

% (e) constellation with matched filter
subplot(2, 3, 5);
plot(real(r(1:3000)), imag(r(1:3000)), '.', 'MarkerSize', 4); hold on;
plot(real(s), imag(s), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
axis equal; grid on; xlim([-2 2]); ylim([-2 2]);
xlabel('I'); ylabel('Q');
title(sprintf('Matched filter (SNR %.1f dB)', snr_mf));

% (f) EVM vs timing offset
subplot(2, 3, 6);
plot(offsets / sps, evmOff, 'o-', 'LineWidth', 1.3);
grid on; xlabel('Timing offset (\times T)'); ylabel('EVM (%)');
title('Timing sensitivity (noiseless)');

%% 7. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P06_matched_filter.png'), 'Resolution', 150);
