%% P04_rx_diversity_mrc.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 4 / 6 - Receive Diversity: Maximal Ratio Combining
%
% Objective
%   Implement maximal ratio combining (MRC) for N_R receive antennas, verify
%   the combining equation of the lecture, and show its two benefits:
%   array gain (the average SNR grows N_R times) and diversity gain (the
%   probability of a deep fade drops N_R times faster with SNR). Then
%   combine transmit and receive diversity (2 x 2).
%
% Why this practice?
%   Receive diversity needs channel knowledge only at the receiver, which
%   estimates it anyway, and gives both array and diversity gain
%   (lecture p.22-24).
%
% Theoretical background (E|h|^2 = 1 per branch, SNR per branch rho)
%   - r = h s + n,  z = h^H r = ||h||^2 s + h^H n
%     -> output SNR  g = rho ||h||^2 = rho (|h1|^2 + ... + |h_NR|^2)
%   - Array gain:     E[g] = N_R rho
%   - Diversity gain: ||h||^2 ~ Gamma(N_R, 1)  ->
%       P(g < g_th) = gammainc(g_th / rho, N_R) ~ (g_th/rho)^N_R / N_R!
%     outage falls N_R decades per 10 dB (diversity order N_R).
%   - 2 x 2 (Alamouti + MRC): g = (rho/2) sum_ij |h_ij|^2  -> diversity order 4

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
rng(4);

%% 1. MRC combining check (N_R = 4)
NR = 4;  K = 1e5;  rho = 10;  N0 = 1/rho;
s  = qam_mapper(info_source(2*K), 4).';
h  = (randn(NR, K) + 1j*randn(NR, K)) / sqrt(2);
n  = sqrt(N0/2) * (randn(NR, K) + 1j*randn(NR, K));
z  = sum(conj(h) .* (h .* s + n), 1);              % h^H r for every symbol
g  = sum(abs(h).^2, 1);
fprintf('MRC, N_R = %d: noiseless part = ||h||^2 s (max error %.1e)\n', NR, ...
        max(abs(sum(conj(h) .* (h .* s), 1) - g .* s)));
fprintf('  noise variance after combining / (||h||^2 N0) = %.3f (theory 1)\n', ...
        mean(abs(z - g.*s).^2 ./ (g * N0)));

%% 2. Array gain: mean output SNR vs N_R
NRlist = [1 2 4 8];
K = 1e6;
fprintf('\nMean output SNR gain (array gain)\n');
mg = zeros(size(NRlist));
for i = 1:numel(NRlist)
    G = sum(abs((randn(NRlist(i), K) + 1j*randn(NRlist(i), K)) / sqrt(2)).^2, 1);
    mg(i) = mean(G);
    fprintf('  N_R = %d : %.3f = %.2f dB (theory %d = %.2f dB)\n', NRlist(i), mg(i), ...
            10*log10(mg(i)), NRlist(i), 10*log10(NRlist(i)));
end

%% 3. Diversity gain: outage probability vs SNR
gth   = 1;                                           % 0 dB threshold
rhoDb = -5:2.5:35;
cfgs  = {'1 x 1', 1, 1; '1 x 2 MRC', 2, 1; '1 x 4 MRC', 4, 1; '2 x 2 Alamouti + MRC', 4, 2};
K = 2e6;
Pout = zeros(size(cfgs, 1), numel(rhoDb));  Pth = Pout;
for c = 1:size(cfgs, 1)
    L = cfgs{c, 2};  split = cfgs{c, 3};              % branches, power split
    G = sum(abs((randn(L, K) + 1j*randn(L, K)) / sqrt(2)).^2, 1) / split;
    for i = 1:numel(rhoDb)
        rho = 10^(rhoDb(i)/10);
        nErr = sum(rho * G < gth);
        Pout(c, i) = nErr / K;
        if nErr < 10, Pout(c, i) = NaN; end              % too few events to trust
        Pth(c, i)  = gammainc(split * gth / rho, L);
    end
end
fprintf('\nOutage probability P(SNR < 0 dB), simulation / theory  (NaN: < 10 events in %d trials)\n', K);
fprintf('  avg SNR | %-14s | %-14s | %-14s | %-20s\n', cfgs{:, 1});
for i = 1:2:numel(rhoDb)
    fprintf('  %5.1f   |', rhoDb(i));
    fprintf(' %.1e/%.1e |', [Pout(:, i) Pth(:, i)].');
    fprintf('\n');
end
fprintf('  diversity order (theory slope between 20 and 30 dB): ');
i20 = find(rhoDb == 20);  i30 = find(rhoDb == 30);
fprintf('%.2f  ', -(log10(Pth(:, i30)) - log10(Pth(:, i20))));
fprintf('\n');

%% 4. Plot
figure('Name', 'P04 Rx Diversity MRC', 'Position', [40 100 1450 450]);

subplot(1, 3, 1);
t  = (0:1e-4:0.1).';
hJ = zeros(numel(t), 4);
for a = 1:4, hJ(:, a) = jakes_fading(100, t); end
plot(t, 10*log10(abs(hJ(:, 1)).^2), 'Color', [0.6 0.6 0.6]); hold on;
plot(t, 10*log10(sum(abs(hJ(:, 1:2)).^2, 2)), 'LineWidth', 1.2);
plot(t, 10*log10(sum(abs(hJ).^2, 2)), 'LineWidth', 1.4); hold off;
grid on; ylim([-25 15]);
xlabel('Time (s)'); ylabel('Combined gain ||h||^2 (dB)');
title('MRC: higher and steadier (f_d = 100 Hz)');
legend('1 antenna', 'MRC, 2 antennas', 'MRC, 4 antennas', 'Location', 'southwest');

subplot(1, 3, 2);
bar(NRlist, 10*log10(mg), 0.5); hold on;
plot(NRlist, 10*log10(NRlist), 'ro-', 'LineWidth', 1.3); hold off;
grid on; xlabel('N_R'); ylabel('Mean SNR gain (dB)');
title('Array gain: 10 log_{10} N_R');
legend('simulated', 'theory', 'Location', 'northwest');

subplot(1, 3, 3);
for c = 1:size(cfgs, 1)
    semilogy(rhoDb, Pout(c, :), 'o', 'LineWidth', 1.3); hold on;
end
set(gca, 'ColorOrderIndex', 1);
for c = 1:size(cfgs, 1)
    semilogy(rhoDb, Pth(c, :), '-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
hold off; grid on; ylim([1e-6 1]);
xlabel('Average SNR per branch (dB)'); ylabel('P(SNR < 0 dB)');
title('Diversity order = slope (line: theory)');
legend(cfgs(:, 1), 'Location', 'southwest');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P04_rx_diversity_mrc.png'), 'Resolution', 150);
