%% P3_ser_rayleigh_raw.m
% Author : PARK, SEHO
% Task   : Homework 1 - Problem 3
%
% Objective
%   Repeat Problems 1 and 2 over a flat Rayleigh fading channel
%       y = (hR + j hI) x + (nR + j nI),  hR, hI, nR, nI ~ N(0, 1/2) (scaled by SNR)
%   and detect the symbols directly from y, i.e. without using h.
%
% Theoretical background
%   - h = |h| e^{j phi}: the channel scales the constellation by |h|
%     (Rayleigh) AND rotates it by phi (uniform in [0, 2 pi)).
%   - A detector that ignores h compares y with the fixed grid. For QPSK the
%     decision is correct only if the rotation stays inside the +-45 deg
%     sector of the right point -> P(correct) <= 1/4, SER -> 3/4 at high SNR.
%   - For 16/64-QAM the amplitude |h| also moves points across the inner
%     decision boundaries, so the SER saturates even higher (about 0.9 and
%     0.97). Only the rare channels with phi ~ 0 and |h| ~ 1 give a correct
%     decision.
%     More SNR does not help: the error is caused by the channel, not noise.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(103);

%% 1. Simulation (Es/N0 axis and Eb/N0 axis)
M     = [4 16 64];
EsN0  = 0:2.5:40;
names = {'QPSK', '16-QAM', '64-QAM'};
opt.minErr = 300;  opt.maxSym = 2e5;
serR = zeros(numel(M), numel(EsN0));
for m = 1:numel(M)
    serR(m, :) = ser_sim(M(m), EsN0, 'rayleigh_raw', opt);
end
fprintf('Rayleigh, detection directly on y (no channel knowledge)\n');
fprintf('  Es/N0 |  QPSK  | 16-QAM | 64-QAM\n');
for i = 1:4:numel(EsN0)
    fprintf('  %4.1f  | %.3f  | %.3f  | %.3f\n', EsN0(i), serR(:, i));
end
fprintf('  high-SNR limit check, QPSK: %.3f (theory 0.750)\n', serR(1, end));

%% 2. One snapshot of the received constellation (16-QAM, 30 dB)
K  = 2000;  N0 = 10^(-30/10);
x  = qam_mapper(randi([0 1], 4*K, 1), 16);
h1 = (randn(K, 1) + 1j*randn(K, 1)) / sqrt(2);
y  = h1 .* x + sqrt(N0/2) * (randn(K, 1) + 1j*randn(K, 1));

%% 3. Plot
figure('Name', 'HW1 P3 Rayleigh raw', 'Position', [60 100 1300 450]);
subplot(1, 3, 1);
for m = 1:numel(M)
    plot(EsN0, serR(m, :), 'o-', 'LineWidth', 1.3); hold on;
end
yline(0.75, ':', '3/4', 'Color', [0.6 0.6 0.6]); hold off;
grid on; ylim([0.6 1]);
xlabel('E_s/N_0 (dB)'); ylabel('Symbol error rate');
title('Rayleigh, detection on y (vs E_s/N_0)');
legend(names, 'Location', 'southwest');

subplot(1, 3, 2);
for m = 1:numel(M)
    plot(EsN0 - 10*log10(log2(M(m))), serR(m, :), 'o-', 'LineWidth', 1.3); hold on;
end
hold off; grid on; ylim([0.6 1]);
xlabel('E_b/N_0 (dB)'); ylabel('Symbol error rate');
title('Rayleigh, detection on y (vs E_b/N_0)');
legend(names, 'Location', 'southwest');

subplot(1, 3, 3);
plot(real(y), imag(y), '.', 'MarkerSize', 4); hold on;
plot(real(x), imag(x), 'w+', 'MarkerSize', 8, 'LineWidth', 1.2); hold off;
axis equal; grid on; xlim([-3 3]); ylim([-3 3]);
xlabel('I'); ylabel('Q');
title('y for 16-QAM at 30 dB: rotated and scaled');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P3_ser_rayleigh_raw.png'), 'Resolution', 150);
