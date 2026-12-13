%% E1_efficiency_plane.m
% Author : PARK, SEHO
% Task   : Homework 1 - Extension 1 (power vs bandwidth efficiency)
%
% Objective
%   Problem 2 asked which axis (Eb/N0 or Es/N0) gives a fair comparison.
%   Put both views into one picture: spectral efficiency (bit/s/Hz) versus
%   the Eb/N0 needed for SER = 1e-3, for QPSK ... 1024-QAM (the 5G NR
%   modulation set), together with the Shannon limit, in AWGN and Rayleigh.
%
% Why this extension?
%   Higher-order QAM buys bandwidth efficiency with power. The gap between
%   each uncoded point and the Shannon curve is the room that channel
%   coding (LDPC in 5G NR) and link adaptation try to close.
%
% Theoretical background
%   - Nyquist signalling: eta = log2 M  bit/s/Hz.
%   - AWGN capacity C = log2(1 + SNR). With SNR = eta Eb/N0 and eta = C:
%       Eb/N0 >= (2^eta - 1) / eta      (-> -1.59 dB as eta -> 0)
%   - Rayleigh (ergodic, CSI at receiver): eta = E[ log2(1 + SNR |h|^2) ].

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
rng(111);

%% 1. Required SNR for SER = 1e-3
M     = [4 16 64 256 1024];
eta   = log2(M);
target = 1e-3;
esA = zeros(size(M));  esR = esA;  serChk = esA;
for m = 1:numel(M)
    esA(m) = fzero(@(x) log10(ser_theory(M(m), x)) - log10(target), [0 50]);
    esR(m) = fzero(@(x) log10(ser_theory(M(m), x, 'rayleigh')) - log10(target), [10 80]);
    serChk(m) = ser_sim(M(m), esA(m), 'awgn', struct('minErr', 2000, 'maxSym', 4e6));
end
ebA = esA - 10*log10(eta);
ebR = esR - 10*log10(eta);

%% 2. Shannon limits
etaC = linspace(0.05, 11, 300);
ebShannon = 10*log10((2.^etaC - 1) ./ etaC);
g  = -log(rand(1, 2e5));                          % |h|^2 ~ Exp(1)
ebRay = zeros(size(etaC));
for i = 1:numel(etaC)
    snr = fzero(@(s) mean(log2(1 + 10^(s/10) * g)) - etaC(i), [-20 60]);
    ebRay(i) = snr - 10*log10(etaC(i));
end

%% 3. Print
fprintf('SER = 1e-3, uncoded square QAM\n');
fprintf('  M     | eta | Es/N0 AWGN | sim SER at that point | Eb/N0 AWGN | Shannon Eb/N0 | gap  | Eb/N0 Rayleigh\n');
for m = 1:numel(M)
    sh = 10*log10((2^eta(m) - 1)/eta(m));
    fprintf('  %-5d | %2d  |  %6.2f    |       %.2e         |  %6.2f    |    %6.2f     | %4.1f |   %6.2f\n', ...
            M(m), eta(m), esA(m), serChk(m), ebA(m), sh, ebA(m) - sh, ebR(m));
end
fprintf('Shannon limit for eta -> 0: %.2f dB\n', 10*log10(log(2)));

%% 4. Plot
figure('Name', 'HW1 E1 Efficiency plane', 'Position', [60 100 700 500]);
plot(ebShannon, etaC, 'w-', 'LineWidth', 1.4); hold on;
plot(ebRay, etaC, '--', 'Color', [0.7 0.7 0.7], 'LineWidth', 1.2);
plot(ebA, eta, 'o-', 'LineWidth', 1.5, 'MarkerSize', 8);
plot(ebR, eta, 's-', 'LineWidth', 1.5, 'MarkerSize', 8);
for m = 1:numel(M)
    text(ebA(m) + 0.6, eta(m), sprintf('%d-QAM', M(m)), 'Color', [0.85 0.85 0.85]);
end
xline(10*log10(log(2)), ':', '-1.59 dB', 'Color', [0.6 0.6 0.6]); hold off;
grid on; xlim([-3 60]); ylim([0 11]);
xlabel('E_b/N_0 (dB)'); ylabel('Spectral efficiency (bit/s/Hz)');
title('Uncoded QAM at SER 10^{-3} vs Shannon limit');
legend('Shannon, AWGN', 'Shannon, Rayleigh (ergodic)', 'uncoded QAM, AWGN', ...
       'uncoded QAM, Rayleigh', 'Location', 'southeast');

%% 5. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_E1_efficiency_plane.png'), 'Resolution', 150);
