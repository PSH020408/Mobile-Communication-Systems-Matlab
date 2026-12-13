%% E2_imperfect_csi.m
% Author : PARK, SEHO
% Task   : Homework 1 - Extension 2 (estimated channel instead of true h)
%
% Objective
%   Problem 4 divided by the TRUE channel h. A real receiver only has an
%   estimate from pilots (DMRS in 5G NR). Measure how much SNR is lost
%   (a) because the pilot itself is noisy, and (b) because the channel has
%   changed since the pilot was sent (Doppler).
%
% Why this extension?
%   It explains why NR transmits several DMRS symbols per slot at high
%   speed and why more pilot energy improves the link.
%
% Theoretical background
%   (a) h_hat = h + e, e ~ CN(0, N0/Np)  (Np pilots, LS estimate).
%       At high SNR the effective SNR is reduced by about (1 + 1/Np):
%       penalty ~ 10 log10(1 + 1/Np)  -> 3 dB for one pilot. No floor,
%       because the estimation error shrinks together with the noise.
%   (b) Pilot of age tau, Jakes channel: rho = J0(2 pi fd tau).
%       h_p = rho h + sqrt(1 - rho^2) w : the error does not shrink with SNR
%       -> irreducible error floor.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(112);

%% 1. (a) Noisy pilot
EsN0  = 0:2.5:40;
Np    = [1 4 Inf];
M     = [4 16];
serA  = zeros(numel(M), numel(Np), numel(EsN0));
for m = 1:numel(M)
    for p = 1:numel(Np)
        serA(m, p, :) = ser_sim(M(m), EsN0, 'rayleigh_est', struct('Np', Np(p)));
    end
end
fprintf('(a) Noisy pilot: SNR penalty at SER = 1e-2 relative to perfect CSI\n');
for m = 1:numel(M)
    ref = interp1(log10(squeeze(serA(m, end, :))), EsN0, -2);
    for p = 1:numel(Np) - 1
        x = interp1(log10(squeeze(serA(m, p, :))), EsN0, -2);
        fprintf('  M = %2d, Np = %d : %.2f dB  (approx. 10log10(1 + 1/Np) = %.2f dB)\n', ...
                M(m), Np(p), x - ref, 10*log10(1 + 1/Np(p)));
    end
end

%% 2. (b) Outdated pilot, 5G-like numbers
fc  = 3.5e9;  v = 120/3.6;  fd = v * fc / 3e8;     % Doppler at 120 km/h
tau = [0 0.1 0.25 0.5] * 1e-3;                      % pilot age [s]
rho = besselj(0, 2*pi*fd*tau);
serB = zeros(numel(tau), numel(EsN0));
for t = 1:numel(tau)
    serB(t, :) = ser_sim(4, EsN0, 'rayleigh_est', struct('Np', Inf, 'rho', rho(t), 'maxSym', 1e6));
end
fprintf('\n(b) Outdated pilot, QPSK, fc = 3.5 GHz, 120 km/h -> fd = %.0f Hz\n', fd);
fprintf('  pilot age | rho = J0(2 pi fd tau) | SER at 40 dB (floor)\n');
for t = 1:numel(tau)
    fprintf('  %5.2f ms  |        %.4f         |   %.2e\n', tau(t)*1e3, rho(t), serB(t, end));
end
fprintf('  (NR slot at 30 kHz SCS = 0.5 ms; DMRS once per slot -> data up to ~0.5 ms old)\n');

%% 3. Plot
figure('Name', 'HW1 E2 Imperfect CSI', 'Position', [60 100 1200 450]);
subplot(1, 2, 1);
st = {'-', '--', ':'};  cl = lines(2);
for m = 1:numel(M)
    for p = 1:numel(Np)
        semilogy(EsN0, squeeze(serA(m, p, :)), st{p}, 'Color', cl(m, :), 'LineWidth', 1.4); hold on;
    end
end
hold off; grid on; ylim([1e-4 1]);
xlabel('E_s/N_0 (dB)'); ylabel('Symbol error rate');
title('(a) Noisy pilot estimate, Rayleigh');
legend('QPSK, N_p = 1', 'QPSK, N_p = 4', 'QPSK, perfect', ...
       '16-QAM, N_p = 1', '16-QAM, N_p = 4', '16-QAM, perfect', 'Location', 'southwest');

subplot(1, 2, 2);
for t = 1:numel(tau)
    semilogy(EsN0, serB(t, :), 'o-', 'LineWidth', 1.3); hold on;
end
hold off; grid on; ylim([1e-5 1]);
xlabel('E_s/N_0 (dB)'); ylabel('Symbol error rate');
title(sprintf('(b) Outdated pilot, QPSK, f_d = %.0f Hz', fd));
legend(arrayfun(@(a) sprintf('pilot age %.2f ms', a*1e3), tau, 'UniformOutput', false), ...
       'Location', 'southwest');

%% 4. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_E2_imperfect_csi.png'), 'Resolution', 150);
