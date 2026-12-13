%% P05_zf_receiver.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 5 / 6 - Spatial Multiplexing with the Zero-Forcing Receiver
%
% Objective
%   Send two independent streams from two antennas at the same time and
%   frequency, separate them with the zero-forcing receiver of the lecture
%   (invert the channel matrix), and measure the price of the inversion:
%   noise enhancement.
%
% Why this practice?
%   Multiplexing gain multiplies the data rate by the number of streams
%   (lecture p.26-28). ZF is the simplest receiver that achieves it; how much
%   SNR it costs decides when multiplexing is worth it (Step 6).
%
% Theoretical background
%   - r = H s + n,  s = [s1; s2]  ->  s_hat = H^-1 r = s + H^-1 n   (p.27)
%     (N_R > N_T: pseudo-inverse (H^H H)^-1 H^H)
%   - Noise on stream k: N0 [(H^H H)^-1]_kk  ->  post-ZF SNR
%       g_k = rho_s / [(H^H H)^-1]_kk,   rho_s = SNR per stream
%   - For Rayleigh H: g_k / rho_s ~ Gamma(N_R - N_T + 1, 1)
%       2 x 2: exponential (diversity 1), N_R = 4, N_T = 2: diversity 3
%     compared with MRC of a single stream on 2 antennas: Gamma(2, 1)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
rng(5);

%% 1. 2 x 2 ZF: noiseless recovery and noisy constellation
M = 16;  K = 4000;  rhoS = 10^(25/10);  N0 = 1/rhoS;
S  = reshape(qam_mapper(info_source(2*K*4), M), 2, K);    % 2 streams
Sh = zeros(size(S));  Sn = Sh;
for k = 1:K
    H = (randn(2) + 1j*randn(2)) / sqrt(2);
    r = H * S(:, k);
    Sn(:, k) = H \ r;                                       % noiseless
    Sh(:, k) = H \ (r + sqrt(N0/2) * (randn(2, 1) + 1j*randn(2, 1)));
end
fprintf('2 x 2 ZF, noiseless: max |H^-1 H s - s| = %.1e\n', max(abs(Sn - S), [], 'all'));

%% 2. Post-ZF SNR: noise enhancement
K = 2e5;
cases = {'2 x 2 ZF', 2, 2; '4 x 2 ZF', 4, 2};
gZF = cell(1, 2);  ratio = zeros(1, 2);
for c = 1:2
    NR = cases{c, 2};  NT = cases{c, 3};
    g = zeros(1, K);  q = zeros(1, 2e4);
    for k = 1:K
        H  = (randn(NR, NT) + 1j*randn(NR, NT)) / sqrt(2);
        Ai = inv(H' * H);
        g(k) = 1 / real(Ai(1, 1));                           % stream 1, per unit rho_s
        if k <= 2e4                                          % measured noise check
            nz = (H' * H) \ (H' * (randn(NR, 1) + 1j*randn(NR, 1)) / sqrt(2));
            q(k) = abs(nz(1))^2 / real(Ai(1, 1));            % should average to 1
        end
    end
    gZF{c} = g;  ratio(c) = mean(q);
end
gMRC = sum(abs((randn(2, K) + 1j*randn(2, K)) / sqrt(2)).^2, 1);   % 1 x 2 MRC, one stream
fprintf('\nNoise on stream 1 / (N0 [(H^H H)^-1]_11): %.3f (2x2), %.3f (4x2)  (theory 1)\n', ratio);
fprintf('Mean post-processing SNR gain (x rho per stream), theory N_R - N_T + 1\n');
fprintf('  2 x 2 ZF, per stream : %.3f [1]\n', mean(gZF{1}));
fprintf('  4 x 2 ZF, per stream : %.3f [3]\n', mean(gZF{2}));
fprintf('  1 x 2 MRC, 1 stream  : %.3f [2]\n', mean(gMRC));
fprintf('  -> 2 x 2 ZF pays %.1f dB per stream vs MRC, but carries 2 streams\n', ...
        10*log10(mean(gMRC)/mean(gZF{1})));

%% 3. Plot
figure('Name', 'P05 ZF Receiver', 'Position', [40 100 1450 450]);

subplot(1, 3, 1);
plot(real(Sh(1, :)), imag(Sh(1, :)), '.', 'MarkerSize', 4); hold on;
plot(real(Sh(2, :)), imag(Sh(2, :)), '.', 'MarkerSize', 4);
plot(real(S(:)), imag(S(:)), 'w+', 'MarkerSize', 8, 'LineWidth', 1.2); hold off;
axis equal; grid on; xlim([-1.8 1.8]); ylim([-1.8 1.8]);
xlabel('I'); ylabel('Q');
title('2 x 2 ZF, two 16-QAM streams, 25 dB');
legend('stream 1', 'stream 2', 'Location', 'southoutside', 'Orientation', 'horizontal');

subplot(1, 3, 2);
xdB = -30:0.5:10;  x = 10.^(xdB/10);
cdf = @(g) arrayfun(@(v) mean(g < v), x);
semilogy(xdB, cdf(gZF{1}), 'LineWidth', 1.4); hold on;
semilogy(xdB, cdf(gZF{2}), 'LineWidth', 1.4);
semilogy(xdB, cdf(gMRC), 'LineWidth', 1.4);
semilogy(xdB, gammainc(x, 1), ':', 'Color', [0.6 0.6 0.6]);
semilogy(xdB, gammainc(x, 3), ':', 'Color', [0.6 0.6 0.6]);
semilogy(xdB, gammainc(x, 2), ':', 'Color', [0.6 0.6 0.6]); hold off;
grid on; ylim([1e-5 1]);
xlabel('Post-processing SNR gain (dB)'); ylabel('P(gain < x)');
title('Noise enhancement (dotted: Gamma(N_R - N_T + 1))');
legend('2 x 2 ZF (per stream)', '4 x 2 ZF (per stream)', '1 x 2 MRC (one stream)', 'Location', 'southeast');

subplot(1, 3, 3);
bar([mean(gZF{1}), mean(gMRC), mean(gZF{2})], 0.5);
set(gca, 'XTickLabel', {'2x2 ZF', '1x2 MRC', '4x2 ZF'});
grid on; ylabel('Mean SNR gain per stream (linear)');
title('Inverting H costs SNR');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P05_zf_receiver.png'), 'Resolution', 150);
