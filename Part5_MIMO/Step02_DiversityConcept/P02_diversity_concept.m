%% P02_diversity_concept.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 2 / 6 - Diversity Gain: uncorrelated vs correlated branches
%
% Objective
%   Reproduce the lecture figure of two fading branches |H1|^2, |H2|^2 and
%   their sum, once for uncorrelated and once for correlated antennas, and
%   measure how much the sum reduces the probability of a deep fade.
%
% Why this practice?
%   Diversity works only if the branches fade independently (lecture p.15-16):
%   when one antenna is in a fade, the other is probably not. Correlated
%   antennas (too close together, or a narrow angular spread) fade together
%   and the benefit disappears.
%
% Theoretical background
%   - Each branch: time-varying Rayleigh fading (Part 2, Step 6, Jakes model)
%   - Correlated branch: h2 = rho h1 + sqrt(1 - rho^2) w,  w independent
%   - Uncorrelated, equal-mean branches, normalized sum g = (|h1|^2 + |h2|^2)/2:
%       P(g < x) = 1 - e^{-2x} (1 + 2x)  ~ 2 x^2   (vs  ~ x  for one branch)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
rng(2);

%% 1. Two branches over 0.1 s (as in the lecture figure)
fd  = 100;                       % maximum Doppler [Hz]
fs  = 10e3;
t   = (0:1/fs:0.1).';
rho = 0.95;                      % correlation of the correlated case
h1  = jakes_fading(fd, t);
h2u = jakes_fading(fd, t);                       % independent second antenna
h2c = rho*h1 + sqrt(1 - rho^2)*jakes_fading(fd, t);

%% 2. Fade statistics over a long record
tL  = (0:1/fs:200).';
a1  = jakes_fading(fd, tL);
a2u = jakes_fading(fd, tL);
a2c = rho*a1 + sqrt(1 - rho^2)*jakes_fading(fd, tL);
g1  = abs(a1).^2;
gu  = (abs(a1).^2 + abs(a2u).^2) / 2;
gc  = (abs(a1).^2 + abs(a2c).^2) / 2;
fprintf('Probability of a deep fade (power below the level, mean power = 1)\n');
fprintf('  level  | one branch | sum, uncorrelated (theory) | sum, correlated rho = %.2f\n', rho);
for xdB = [-10 -20]
    x = 10^(xdB/10);
    fprintf('  %3d dB |   %.4f   |     %.5f  (%.5f)       |    %.4f\n', xdB, mean(g1 < x), ...
            mean(gu < x), 1 - exp(-2*x)*(1 + 2*x), mean(gc < x));
end
fprintf('  power std [dB]: one branch %.1f, uncorrelated sum %.1f, correlated sum %.1f\n', ...
        std(10*log10(g1)), std(10*log10(gu)), std(10*log10(gc)));

%% 3. Plot
figure('Name', 'P02 Diversity Concept', 'Position', [40 100 1450 450]);
ttl = {'Uncorrelated channel', sprintf('Correlated channel (\\rho = %.2f)', rho)};
H2  = {h2u, h2c};
for c = 1:2
    subplot(1, 3, c);
    plot(t, 10*log10(abs(h1).^2), 'LineWidth', 1); hold on;
    plot(t, 10*log10(abs(H2{c}).^2), 'LineWidth', 1);
    plot(t, 10*log10(abs(h1).^2 + abs(H2{c}).^2), 'LineWidth', 1.8); hold off;
    grid on; ylim([-30 15]);
    xlabel('Time (s)'); ylabel('Power level (dB)');
    title(ttl{c});
    legend('|H_1|^2', '|H_2|^2', '|H_1|^2 + |H_2|^2', 'Location', 'southwest');
end

subplot(1, 3, 3);
xdB = -30:0.5:8;
cdf = @(g) arrayfun(@(x) mean(g < 10^(x/10)), xdB);
semilogy(xdB, cdf(g1), 'LineWidth', 1.4); hold on;
semilogy(xdB, cdf(gu), 'LineWidth', 1.4);
semilogy(xdB, cdf(gc), 'LineWidth', 1.4);
x = 10.^(xdB/10);
semilogy(xdB, 1 - exp(-x), ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2);
semilogy(xdB, 1 - exp(-2*x).*(1 + 2*x), '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2); hold off;
grid on; ylim([1e-5 1]);
xlabel('Normalized power level (dB)'); ylabel('P(power < level)');
title('Deep fades become rare only without correlation');
legend('one branch', 'sum, uncorrelated', sprintf('sum, \\rho = %.2f', rho), ...
       'theory, one branch', 'theory, 2 uncorrelated', 'Location', 'southeast');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P02_diversity_concept.png'), 'Resolution', 150);
