%% P02_shadowing.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 2 / 7 - Shadowing (log-normal) and path loss exponent
%
% Objective
%   Add log-normal shadowing to the log-distance model, and obtain the path
%   loss exponent and the shadowing spread from scattered "measurements"
%   (lecture p.12-20).
%
% Why this practice?
%   Two users at the same distance can see path losses that differ by more
%   than 10 dB (lecture p.15-17). The lecture asks how the path loss
%   exponent is obtained: by fitting the model to measured data, the way
%   measurement campaigns such as MacCartney et al. (Globecom 2013) do.
%
% Theoretical background
%   - PL(d) = PL_F(d0) + 10 n log10(d/d0) + X_sigma,  X_sigma ~ N(0, sigma^2) [dB]
%   - Gaussian in dB  ->  the linear power gain is log-normal.
%   - Least-squares (MMSE) fit of n with a fixed close-in reference d0;
%     sigma = RMS of the residual. The only parameter of shadow fading is
%     its variance (lecture p.20).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. Parameters
fc      = 3.5e9;
n_true  = 3.2;                  % urban environment
sigma   = 8;                    % dB (typical urban macro shadowing)
numMeas = 1000;
rng(2026);

%% 2. Synthetic measurement campaign
d  = 10.^(1 + 2*rand(numMeas, 1));               % 10 m ... 1 km, log-uniform
PL = shadowing_pathloss(d, fc, n_true, sigma);

%% 3. Fit the model
[n_hat, s_hat] = fit_pathloss(d, PL, fc);
fprintf('Fit from %d samples\n', numMeas);
fprintf('  path loss exponent n : true %.2f, estimated %.3f\n', n_true, n_hat);
fprintf('  shadowing sigma      : true %.2f dB, estimated %.3f dB\n', sigma, s_hat);

%% 4. Shadowing distribution
X = PL - logdist_pathloss(d, fc, n_true);         % shadowing samples [dB]
fprintf('Shadowing samples: mean %.2f dB, std %.2f dB (model 0, %d dB)\n', mean(X), std(X), sigma);
fprintf('Same distance, different loss: 90 %% of the users lie within +-%.1f dB of the mean loss\n', ...
        1.645*sigma);

%% 5. Plot
figure('Name', 'P02 Shadowing', 'Position', [40 100 1250 450]);

% (a) scatter of measured path loss and fitted model
subplot(1, 2, 1);
semilogx(d, PL, '.', 'MarkerSize', 6); hold on;
dd = logspace(1, 3, 100);
semilogx(dd, logdist_pathloss(dd, fc, n_true), 'LineWidth', 2);
semilogx(dd, logdist_pathloss(dd, fc, n_hat), '--', 'LineWidth', 2);
semilogx(dd, logdist_pathloss(dd, fc, n_hat) + [1; -1]*s_hat, ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2);
hold off; grid on;
xlabel('Distance (m)'); ylabel('Path loss (dB)');
title(sprintf('Measurements: n = %.2f, \\sigma = %.1f dB (fit)', n_hat, s_hat));
legend('samples', sprintf('true n = %.1f', n_true), 'MMSE fit', '\pm\sigma', 'Location', 'northwest');

% (b) shadowing histogram in dB
subplot(1, 2, 2);
histogram(X, 40, 'Normalization', 'pdf'); hold on;
x = linspace(-4, 4, 200) * sigma;
plot(x, exp(-x.^2/(2*sigma^2)) / (sigma*sqrt(2*pi)), 'r-', 'LineWidth', 1.5); hold off;
grid on;
xlabel('Shadowing X_\sigma (dB)'); ylabel('PDF');
title('Shadowing is Gaussian in dB (log-normal)');
legend('samples', 'N(0, \sigma^2)', 'Location', 'northeast');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P02_shadowing.png'), 'Resolution', 150);
