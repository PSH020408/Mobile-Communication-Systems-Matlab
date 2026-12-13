%% P07_ml_detection.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 7 / 9 - Demodulation (Maximum-Likelihood Detection)
%
% Objective
%   Implement the ML detector of the lecture note in software, check that
%   the distance and correlation metrics give identical decisions, and
%   visualize the decision regions of 4-QAM and 16-QAM.
%
% Why this practice?
%   The detector turns each noisy sample into a hard decision. The lecture
%   asks how the ML rule is implemented in software (p.31): here it is a
%   vectorized minimum-distance search. Measuring symbol and bit errors at
%   one Eb/N0 prepares the full SER/BER curves of Step 9.
%
% Theoretical background
%   - MAP: maximize P(s_m | y). With P(s_m) = 1/M (equiprobable) this is
%     the same as ML: maximize the likelihood f(y | s_m).
%   - AWGN likelihood: f(y | s_m) ~ exp(-|y - s_m|^2 / N0), so
%     ML = minimum Euclidean distance (decision regions = Voronoi cells,
%     for square QAM simply a grid of rectangles).
%   - Correlation form: argmax Re{y s_m*} - |s_m|^2/2 (p.28).
%   - With Gray mapping, one symbol error usually flips one bit:
%     BER ~ SER / log2(M).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Parameters
Rc      = 3/6;
sps     = 8;
span    = 10;
alpha   = 0.25;

%% 2. Full link Tx -> AWGN -> matched filter for a given M and Eb/N0
P = [1 1 0; 0 1 1; 1 0 1];
[G, ~]    = lbc_matrices(P);
bits      = info_source(3e4, 2026);
codedBits = channel_encoder(bits, G);
h         = rrc_pulse(alpha, span, sps);

% local helper (anonymous function) running Steps 3-6
runLink = @(M, EbN0) rx_matched_filter( ...
    awgn_channel(pulse_shaper(qam_mapper(codedBits, M), h, sps), ...
                 ebn0_to_esn0(EbN0, M, Rc)), ...
    h, sps, numel(codedBits) / log2(M));

%% 3. 16-QAM at Eb/N0 = 10 dB
M = 16;  EbN0_dB = 10;
rng(1);
s = qam_mapper(codedBits, M);
r = runLink(M, EbN0_dB);

[bHat_d, sHat_d, idx_d] = ml_detector(r, M, 'distance');
[bHat_c, ~,      idx_c] = ml_detector(r, M, 'correlation');

numSymErr = sum(abs(sHat_d - s) > 1e-9);
numBitErr = sum(bHat_d ~= codedBits);
SER = numSymErr / numel(s);
BER = numBitErr / numel(codedBits);

fprintf('16-QAM, Eb/N0 = %d dB (coded bits, before channel decoding)\n', EbN0_dB);
fprintf('  distance == correlation decisions : %s\n', mat2str(isequal(idx_d, idx_c)));
fprintf('  symbol errors : %d / %d  ->  SER = %.4f\n', numSymErr, numel(s), SER);
fprintf('  bit errors    : %d / %d  ->  BER = %.4f\n', numBitErr, numel(codedBits), BER);
fprintf('  BER / SER     : %.3f  (Gray mapping -> about 1/log2(M) = %.3f)\n', BER/SER, 1/log2(M));

% noiseless sanity check: no errors expected
r0 = rx_matched_filter(pulse_shaper(s, h, sps), h, sps, numel(s));
fprintf('  noiseless bit errors : %d\n', sum(ml_detector(r0, M) ~= codedBits));

% cross-check: same decided POINTS as toolbox qamdemod (bit labels differ)
sHat_tb = qammod(qamdemod(r, M, 'UnitAveragePower', true), M, 'UnitAveragePower', true);
fprintf('  same decided points as qamdemod : %s\n', mat2str(max(abs(sHat_tb - sHat_d)) < 1e-9));

%% 4. 4-QAM at a low Eb/N0 (lecture example s1..s4, p.30)
M4 = 4;  EbN0_4 = 2;
rng(2);
s4 = qam_mapper(codedBits, M4);
r4 = runLink(M4, EbN0_4);
[~, sHat4] = ml_detector(r4, M4);
SER4 = mean(abs(sHat4 - s4) > 1e-9);
fprintf('\n4-QAM,  Eb/N0 = %d dB: SER = %.4f\n', EbN0_4, SER4);

%% 5. Plot
figure('Name', 'P07 ML Detection', 'Position', [50 80 1400 470]);
g = linspace(-1.6, 1.6, 401);
[GI, GQ] = meshgrid(g, g);                     % grid of test points

% (a) 4-QAM decision regions
subplot(1, 3, 1);
[~, ~, reg] = ml_detector(GI(:) + 1j*GQ(:), M4);
imagesc(g, g, reshape(reg, size(GI)), 'AlphaData', 0.35); axis xy; hold on;
colormap(gca, lines(M4));
K = 1500;
ok = abs(sHat4(1:K) - s4(1:K)) < 1e-9;
plot(real(r4(ok)),  imag(r4(ok)),  '.', 'Color', [0.85 0.85 0.85], 'MarkerSize', 5);
plot(real(r4(~ok)), imag(r4(~ok)), 'r.', 'MarkerSize', 8);
c4 = qam_mapper([0 0 0 1 1 0 1 1].', M4);
plot(real(c4), imag(c4), 'kp', 'MarkerSize', 14, 'MarkerFaceColor', 'y');
hold off; axis equal; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
xlabel('I'); ylabel('Q');
title(sprintf('4-QAM regions, E_b/N_0 = %d dB (red: errors)', EbN0_4));

% (b) 16-QAM decision regions with received samples
subplot(1, 3, 2);
[~, ~, reg] = ml_detector(GI(:) + 1j*GQ(:), M);
imagesc(g, g, reshape(reg, size(GI)), 'AlphaData', 0.35); axis xy; hold on;
colormap(gca, lines(M));
ok = abs(sHat_d(1:K) - s(1:K)) < 1e-9;
plot(real(r(ok)),  imag(r(ok)),  '.', 'Color', [0.85 0.85 0.85], 'MarkerSize', 5);
plot(real(r(~ok)), imag(r(~ok)), 'r.', 'MarkerSize', 8);
c16 = qam_mapper(reshape((dec2bin(0:15, 4) - '0').', [], 1), M);
plot(real(c16), imag(c16), 'kp', 'MarkerSize', 12, 'MarkerFaceColor', 'y');
hold off; axis equal; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
xlabel('I'); ylabel('Q');
title(sprintf('16-QAM regions, E_b/N_0 = %d dB (red: errors)', EbN0_dB));

% (c) how the detector decides one sample: distances to all 16 points
subplot(1, 3, 3);
e  = find(~ok, 1);                             % first erroneous sample
re = r(e);
hC = plot(real(c16), imag(c16), 'o', 'MarkerSize', 8, 'LineWidth', 1.5); hold on;
for m = 1:M
    plot([real(re) real(c16(m))], [imag(re) imag(c16(m))], ':', 'Color', [0.6 0.6 0.6]);
end
hD = plot([real(re) real(sHat_d(e))], [imag(re) imag(sHat_d(e))], 'g-', 'LineWidth', 2);
hS = plot(real(s(e)), imag(s(e)), 'ms', 'MarkerSize', 14, 'LineWidth', 2);
hR = plot(real(re), imag(re), 'r*', 'MarkerSize', 12, 'LineWidth', 1.5);
hold off; axis equal; grid on; xlim([-1.4 1.4]); ylim([-1.4 1.4]);
xlabel('I'); ylabel('Q');
title('ML decision = nearest point');
% pass only the handles we want in the legend (h = graphics handle)
legend([hC hR hD hS], {'constellation', 'received r', 'min distance -> decision', ...
       'actually sent'}, 'Location', 'southoutside', 'NumColumns', 2);

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P07_ml_detection.png'), 'Resolution', 150);
