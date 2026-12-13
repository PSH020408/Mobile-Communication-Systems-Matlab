%% P02_cfo.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 2 / 6 - Carrier Frequency Offset (integer and fractional)
%
% Objective
%   Show what an integer CFO and a fractional CFO do to the OFDM
%   subcarriers, verify the attenuation / common phase / ICI expressions of
%   the lecture, and translate the result into hardware terms: how many ppm
%   of oscillator error or how fast a user can move before 16-QAM breaks.
%
% Why this practice?
%   Subcarriers are orthogonal only if transmitter and receiver use the
%   same carrier frequency (lecture p.18). Oscillator mismatch and Doppler
%   both shift the carrier, and the result is measured in units of the
%   subcarrier spacing.
%
% Theoretical background (lecture p.20-24)
%   - eps = f_off / Delta_f = eps_I (integer) + eps_F (fractional)
%   - Integer CFO: Y[k] = X[k - eps_I]   (cyclic shift, orthogonality kept)
%   - Fractional CFO:
%       Y[k] = e^{j pi eps (N-1)/N} sin(pi eps)/(N sin(pi eps/N)) H[k] X[k] + I[k]
%     -> common phase error, attenuation, and ICI from all other subcarriers
%   - SIR = Pdes / (1 - Pdes)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(2);

%% 1. Integer CFO = cyclic shift of the subcarriers
N = 64;  Ncp = 16;  S = 20;  M = 16;
X = reshape(qam_mapper(info_source(N*S*4), M), N, S);
x = ofdm_mod(X, Ncp);
Y = ofdm_demod(apply_cfo(x, 3, N), N, Ncp, S);
% each symbol also picks up a common phase e^{j2pi*3*(start)/N}; remove it per symbol
Yi = circshift(Y, -3, 1);
cp = sum(Yi .* conj(X), 1) ./ sum(abs(X).^2, 1);
fprintf('Integer CFO = 3: Y[k] = X[k-3] up to a common phase, max error %.1e\n', ...
        max(abs(Yi ./ cp - X), [], 'all'));

%% 2. Fractional CFO: attenuation, common phase, ICI (simulation vs theory)
N = 1024;  Ncp = 72;  S = 20;
epsList = 0:0.02:0.5;
Pd = zeros(size(epsList));  Pi = zeros(size(epsList));  cpeS = zeros(size(epsList));
for i = 1:numel(epsList)
    X = reshape(qam_mapper(info_source(N*S*4), M), N, S);
    x = ofdm_mod(X, Ncp);
    r = apply_cfo(x, epsList(i), N);
    Y = ofdm_demod(r, N, Ncp, S);
    % remove the per-symbol phase e^{j2pi eps (s-1)(N+Ncp)/N} that accumulates over time
    st = exp(1j*2*pi*epsList(i)*((0:S-1)*(N+Ncp) + Ncp)/N);
    Y  = Y ./ st;
    g  = sum(Y .* conj(X), 'all') / sum(abs(X).^2, 'all');   % wanted complex gain
    Pd(i)   = abs(g)^2;
    Pi(i)   = mean(abs(Y - g*X).^2, 'all');
    cpeS(i) = angle(g);
end
[PdT, PiT, cpeT] = cfo_ici_theory(epsList, N);
sirS = 10*log10(Pd ./ Pi);   sirT = 10*log10(PdT ./ PiT);
fprintf('\nFractional CFO, N = %d\n', N);
fprintf('  eps  | wanted power sim / th | CPE sim / th [deg] | SIR sim / th [dB]\n');
for e = [0.02 0.1 0.2 0.3 0.5]
    i = find(abs(epsList - e) < 1e-9);
    fprintf('  %.2f |   %.4f / %.4f     |  %5.1f / %5.1f     | %5.1f / %5.1f\n', e, ...
            Pd(i), PdT(i), cpeS(i)*180/pi, cpeT(i)*180/pi, sirS(i), sirT(i));
end

%% 3. Constellations as on lecture p.24 (N = 64, 16-QAM)
N = 64;  Ncp = 16;  S = 200;
epsShow = [0 0.1 0.3 0.5];
X = reshape(qam_mapper(info_source(N*S*4), M), N, S);
x = ofdm_mod(X, Ncp);
Ys = cell(size(epsShow));
for i = 1:numel(epsShow)
    Y  = ofdm_demod(apply_cfo(x, epsShow(i), N), N, Ncp, S);
    st = exp(1j*2*pi*epsShow(i)*((0:S-1)*(N+Ncp) + Ncp)/N);
    Ys{i} = Y ./ st;                             % keep the CPE of the lecture formula
end

%% 4. Plot
figure('Name', 'P02 CFO', 'Position', [40 60 1350 800]);
for i = 1:numel(epsShow)
    subplot(2, 3, i + (i > 2));
    plot(real(Ys{i}(:)), imag(Ys{i}(:)), '.', 'MarkerSize', 3); hold on;
    plot(real(X(:)), imag(X(:)), 'r+', 'MarkerSize', 8, 'LineWidth', 1.2); hold off;
    axis equal; grid on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
    xlabel('I'); ylabel('Q');
    title(sprintf('\\epsilon_f = %.1f', epsShow(i)));
end

subplot(2, 3, 3);
plot(epsList, 10*log10(PdT), 'LineWidth', 1.5); hold on;
plot(epsList, 10*log10(Pd), 'o', 'LineWidth', 1.2);
plot(epsList, 10*log10(PiT), 'LineWidth', 1.5);
plot(epsList, 10*log10(Pi), 's', 'LineWidth', 1.2); hold off;
grid on; ylim([-50 2]);
xlabel('\epsilon_f'); ylabel('Power (dB)');
title('Wanted vs ICI power (line: theory)');
legend('wanted, theory', 'wanted, sim', 'ICI, theory', 'ICI, sim', 'Location', 'southeast');

subplot(2, 3, 6);
plot(epsList, sirT, 'LineWidth', 1.5); hold on;
plot(epsList, sirS, 'o', 'LineWidth', 1.2); hold off;
grid on; ylim([-5 50]);
xlabel('\epsilon_f'); ylabel('SIR (dB)');
title('Signal-to-ICI ratio');
legend('theory', 'sim', 'Location', 'northeast');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P02_cfo.png'), 'Resolution', 150);
