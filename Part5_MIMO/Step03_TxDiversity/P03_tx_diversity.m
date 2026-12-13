%% P03_tx_diversity.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 3 / 6 - Transmit Diversity: antenna selection, MRT, Alamouti STBC
%
% Objective
%   Implement the three transmit-diversity schemes of the lecture for two
%   transmit antennas and one receive antenna, verify their combining
%   equations, and compare their effective SNR.
%
% Why this practice?
%   A handset often has one receive antenna, so diversity must come from
%   the base station's antennas (lecture p.17-21). Which scheme is possible
%   depends on how much the transmitter knows about the channel.
%
% Theoretical background (total transmit power fixed, SNR = rho)
%   - Antenna selection (needs which antenna is better): g = rho max(|h1|^2, |h2|^2)
%   - MRT (needs full channel, w = h^H/||h||):  y = ||h|| s + n
%       g_MRT  = rho (|h1|^2 + |h2|^2)
%   - Alamouti STBC (no channel knowledge at the Tx): half the power per antenna
%       g_STBC = (rho/2) (|h1|^2 + |h2|^2)    -> MRT is 3 dB better
%   - With E|h|^2 = 1: mean gains 1 (SISO), 1.5 (selection), 1 (STBC), 2 (MRT)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
rng(3);

%% 1. Noiseless check of the combining equations
K  = 10000;                                    % channel realizations (2 symbols each)
s  = qam_mapper(info_source(4*2*K), 16);        % 2K 16-QAM symbols
h  = (randn(2, K) + 1j*randn(2, K)) / sqrt(2);  % h1, h2 per realization
hh = repelem(h, 1, 2);                          % constant over the two slots

X  = alamouti_encode(s);
y  = sum(hh .* X, 1);                           % one receive antenna
[s1h, s2h] = alamouti_combine(y(1:2:end), y(2:2:end), h(1,:), h(2,:));
g2 = sum(abs(h).^2, 1);
sh = zeros(size(s));  sh(1:2:end) = s1h ./ g2 * sqrt(2);  sh(2:2:end) = s2h ./ g2 * sqrt(2);
fprintf('Alamouti, noiseless: max |s_hat - s| = %.1e  (orthogonal: no cross-talk)\n', max(abs(sh - s)));

w   = conj(h) ./ sqrt(g2);                      % MRT precoder, unit power
yM  = sum(h .* w, 1);                           % effective gain for one symbol
fprintf('MRT: effective gain h^T w = ||h||, max error %.1e\n', max(abs(yM - sqrt(g2))));

%% 2. Effective SNR (per unit transmit SNR)
rhoDb = 10;  rho = 10^(rhoDb/10);  N0 = 1/rho;
n   = sqrt(N0/2) * (randn(size(y)) + 1j*randn(size(y)));
[a1, a2] = alamouti_combine(y(1:2:end) + n(1:2:end), y(2:2:end) + n(2:2:end), h(1,:), h(2,:));
eS  = [a1 - s1h, a2 - s2h];                     % noise part after combining
% Alamouti output = (g2/sqrt2) s + noise of variance g2 N0  ->  SNR = rho g2 / 2
fprintf('\nAlamouti combiner at %d dB: noise variance / (g2 N0) = %.3f (theory 1)\n', ...
        rhoDb, mean(abs(eS).^2 ./ ([g2 g2] * N0)));
fprintf('  -> effective SNR = (g2/sqrt(2))^2 / (g2 N0) = rho g2 / 2\n');

gSISO = abs(h(1,:)).^2;
gSel  = max(abs(h).^2, [], 1);
gMRT  = g2;
gSTBC = g2 / 2;
fprintf('\nMean effective SNR gain (x rho), theory in brackets\n');
fprintf('  SISO              : %.3f [1]\n', mean(gSISO));
fprintf('  antenna selection : %.3f [1.5]\n', mean(gSel));
fprintf('  Alamouti STBC     : %.3f [1]\n', mean(gSTBC));
fprintf('  MRT               : %.3f [2]\n', mean(gMRT));
fprintf('  MRT / STBC        : %.2f dB [3.01 dB]\n', 10*log10(mean(gMRT)/mean(gSTBC)));

%% 3. Plot
figure('Name', 'P03 Tx Diversity', 'Position', [40 100 1300 450]);

subplot(1, 2, 1);
k = 1:200;
plot(k, 10*log10(gSISO(k)), 'Color', [0.6 0.6 0.6]); hold on;
plot(k, 10*log10(gSel(k)), 'LineWidth', 1.1);
plot(k, 10*log10(gSTBC(k)), 'LineWidth', 1.1);
plot(k, 10*log10(gMRT(k)), 'LineWidth', 1.1); hold off;
grid on; ylim([-25 10]);
xlabel('Channel realization'); ylabel('Effective SNR gain (dB)');
title('Same channels, four schemes');
legend('SISO', 'antenna selection', 'Alamouti', 'MRT', 'Location', 'southwest');

subplot(1, 2, 2);
xdB = -30:0.5:10;  x = 10.^(xdB/10);
cdf = @(g) arrayfun(@(v) mean(g < v), x);
semilogy(xdB, cdf(gSISO), 'LineWidth', 1.4); hold on;
semilogy(xdB, cdf(gSel), 'LineWidth', 1.4);
semilogy(xdB, cdf(gSTBC), 'LineWidth', 1.4);
semilogy(xdB, cdf(gMRT), 'LineWidth', 1.4);
semilogy(xdB, 1 - exp(-x), ':', 'Color', [0.6 0.6 0.6]);
semilogy(xdB, (1 - exp(-x)).^2, ':', 'Color', [0.6 0.6 0.6]);
semilogy(xdB, 1 - exp(-2*x).*(1 + 2*x), ':', 'Color', [0.6 0.6 0.6]);
semilogy(xdB, 1 - exp(-x).*(1 + x), ':', 'Color', [0.6 0.6 0.6]); hold off;
grid on; ylim([1e-4 1]);
xlabel('Effective SNR gain g / \rho (dB)'); ylabel('P(gain < x)');
title('MRT = Alamouti shifted by 3 dB (dotted: theory)');
legend('SISO', 'antenna selection', 'Alamouti', 'MRT', 'Location', 'southeast');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P03_tx_diversity.png'), 'Resolution', 150);
