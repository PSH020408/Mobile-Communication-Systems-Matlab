%% P07_statistical_model.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 7 / 7 - Statistical Channel Model (Rayleigh fading)
%
% Objective
%   Model the small-scale fading gain statistically (lecture p.41): many
%   paths with random amplitude and phase add up to a complex Gaussian
%   gain. Verify its amplitude, phase and power distributions.
%
% Why this practice?
%   A receiver cannot know every scatterer, so the channel is described by
%   its statistics. The power distribution shows how often deep fades
%   happen - the reason fading channels are much harder than AWGN.
%
% Theoretical background (E|h|^2 = 1)
%   - h = sum of many random paths -> complex Gaussian (central limit theorem)
%   - Envelope |h|: Rayleigh,  f(r) = 2 r exp(-r^2)
%   - Phase: uniform on [-pi, pi)
%   - Power |h|^2: exponential,  P(|h|^2 < x) = 1 - exp(-x)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
rng(7);

%% 1. Sum of many random paths (lecture p.41: random amplitudes and phases)
N      = 1e5;                   % channel realizations
Lpaths = 50;                    % paths per realization
a   = rand(N, Lpaths);                            % random amplitudes
phi = 2*pi*rand(N, Lpaths);                       % random phases
h   = sum(a .* exp(1j*phi), 2);
h   = h / sqrt(mean(abs(h).^2));                  % normalize E|h|^2 = 1
hG  = rician_channel(N, 0);                       % direct complex Gaussian model

fprintf('Sum of %d random paths vs complex Gaussian model\n', Lpaths);
fprintf('  E|h|^2              : %.3f vs %.3f\n', mean(abs(h).^2), mean(abs(hG).^2));
fprintf('  E|h| (theory %.3f)  : %.3f vs %.3f\n', sqrt(pi)/2, mean(abs(h)), mean(abs(hG)));

%% 2. Fade probability
p2 = abs(h).^2;
fprintf('\n  level   | P(|h|^2 < level) sim | theory 1 - e^{-x}\n');
for xdB = [-10 -20 -30]
    x = 10^(xdB/10);
    fprintf('  %4d dB |       %.4f          |   %.4f\n', xdB, mean(p2 < x), 1 - exp(-x));
end

%% 3. Plot
figure('Name', 'P07 Statistical Model', 'Position', [40 100 1450 450]);

subplot(1, 3, 1);
histogram(abs(h), 0:0.025:3, 'Normalization', 'pdf'); hold on;
r = linspace(0, 3, 300);
plot(r, 2*r.*exp(-r.^2), 'r-', 'LineWidth', 1.5); hold off;
grid on; xlabel('|h|'); ylabel('PDF');
title('Envelope: Rayleigh');
legend('sum of random paths', '2r e^{-r^2}', 'Location', 'northeast');

subplot(1, 3, 2);
histogram(angle(h)*180/pi, -180:5:180, 'Normalization', 'pdf'); hold on;
yline(1/360, 'r-', 'LineWidth', 1.5); hold off;
grid on; xlim([-180 180]);
xlabel('Phase of h (deg)'); ylabel('PDF');
title('Phase: uniform');

subplot(1, 3, 3);
xdB = -40:0.5:10;
semilogy(xdB, arrayfun(@(x) mean(p2 < 10^(x/10)), xdB), 'LineWidth', 1.5); hold on;
semilogy(xdB, 1 - exp(-10.^(xdB/10)), 'r--', 'LineWidth', 1.2); hold off;
grid on; ylim([1e-5 1]);
xlabel('Fade level |h|^2 (dB)'); ylabel('P(|h|^2 < level)');
title('Deep fades: 10x rarer per 10 dB');
legend('simulated', '1 - e^{-x}', 'Location', 'southeast');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P07_statistical_model.png'), 'Resolution', 150);
