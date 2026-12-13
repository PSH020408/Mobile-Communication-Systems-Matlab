%% P05_cyclic_prefix_fde.m
% Author : PARK, SEHO
% Part   : Part 3. OFDM
% Step   : 5 / 5 - Cyclic Prefix and One-Tap Frequency-Domain Equalization
%
% Objective
%   Verify that the cyclic prefix turns the channel's linear convolution
%   into a circular one, so every subcarrier only sees a complex gain
%   (Y_k = H_k X_k). Then run OFDM and the single-carrier link of Part 2
%   over the same Vehicular A channel and bandwidth, and see where OFDM
%   loses bits.
%
% Why this practice?
%   This is the central result of Note 3 (p.34-39): with a CP longer than
%   the channel, a frequency-selective channel becomes N independent flat
%   channels that a single division per subcarrier can equalize - the
%   problem that broke the one-tap single-carrier receiver in Part 2.
%
% Theoretical background
%   - CP of length Ncp >= L - 1:  y_s = h (*)_N x_s  (circular convolution)
%     -> Y_k = H_k X_k,  H_k = sum_l h[l] e^{-j 2 pi k l / N}   (p.38-39)
%   - Zero-forcing one-tap equalizer: X_hat_k = Y_k / H_k
%   - Each subcarrier is a flat Rayleigh channel -> uncoded OFDM BER equals
%     the flat Rayleigh BER (Part 2, Step 7 statistics; berfading), diversity order 1.
%   - CP overhead: rate x N/(N+Ncp), energy loss 10 log10((N+Ncp)/N) dB.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
rng(5);

%% 1. LTE-like numerology
N   = 1024;  df = 15e3;  fs = N*df;            % 15.36 MHz
Ncp = 72;                                       % normal CP, 4.69 us
M   = 16;
[tau, PdB] = pdp_model('VehA');

%% 2. Linear convolution + CP == circular convolution
X  = reshape(qam_mapper(info_source(N*4*3), M), N, 3);
hc = multipath_fir(tau, multipath_taps(PdB), fs, 2);
x  = ofdm_mod(X, Ncp);
y  = conv(x, hc);
blk = reshape(y(1:(N+Ncp)*3), N+Ncp, 3);
y2  = blk(Ncp+1:end, 2);                        % symbol 2 after CP removal
x2  = ifft(X(:, 2)) * sqrt(N);
fprintf('Channel length %d samples (%.2f us), CP %d samples (%.2f us)\n', ...
        numel(hc), numel(hc)/fs*1e6, Ncp, Ncp/fs*1e6);
fprintf('  max |y - cconv(x, h, N)| = %.1e\n', max(abs(y2 - cconv(x2, hc, N))));
Y = ofdm_demod(y, N, Ncp, 3);
fprintf('  max |Y - H.*X|           = %.1e\n', max(abs(Y - fft(hc, N) .* X), [], 'all'));

%% 3. BER: OFDM (one-tap FDE) vs single carrier (one-tap) over Vehicular A
cfg = struct('M', M, 'N', N, 'Ncp', Ncp, 'fs', fs, 'pdp', 'VehA', ...
             'symbolsPerFrame', 1, 'minErrors', 1000, 'maxBits', 1e7, 'minFrames', 50);
EbList = 0:4:40;
berO = nan(size(EbList));
for i = 1:numel(EbList)
    r = ofdm_link_sim(EbList(i), cfg);
    berO(i) = r.ber;
    if r.bitErr < 10, break; end
end

% single carrier in the same 15.36 MHz: RRC 0.25 -> 12.288 MBd (Part 2 receiver)
sc.sps = 8;  sc.span = 10;  sc.alpha = 0.25;
Rs   = fs / (1 + sc.alpha);
berS = nan(size(EbList));
for i = 1:numel(EbList)
    N0 = 10^(-ebn0_to_esn0(EbList(i), M, 1)/10);
    err = 0;  tot = 0;
    for rr = 1:60
        bits = info_source(4*2000);
        s    = qam_mapper(bits, M);
        [r0, ~, h1] = singlecarrier_multipath(s, tau, multipath_taps(PdB), Rs, sc);
        rN   = r0 + sqrt(N0/2) * (randn(size(r0)) + 1j*randn(size(r0))) / h1;  % MF noise / one-tap gain
        err  = err + sum(ml_detector(rN, M) ~= bits);
        tot  = tot + numel(bits);
    end
    berS(i) = err / tot;
end
fprintf('\n16-QAM over Vehicular A, same 15.36 MHz band\n');
fprintf('  Eb/N0 | OFDM (CP 72, one-tap) | single carrier (one-tap) | flat Rayleigh theory\n');
for i = 1:3:numel(EbList)
    fprintf('  %3d dB |      %.2e         |       %.2e           |   %.2e\n', EbList(i), ...
            berO(i), berS(i), berfading(EbList(i), 'qam', M, 1));
end

%% 4. Where does OFDM make errors? One fixed channel, many symbols
rng(55);
hc  = multipath_fir(tau, multipath_taps(PdB), fs, 2);
Hk  = fft(hc, N);
S   = 400;
bits = info_source(N*S*4);
X   = reshape(qam_mapper(bits, M), N, S);
y   = awgn_channel(conv(ofdm_mod(X, Ncp), hc), ebn0_to_esn0(20, M, 1));
Z   = ofdm_demod(y, N, Ncp, S) ./ Hk;
e   = reshape(ml_detector(Z(:), M) ~= bits, 4, N, S);
berK = squeeze(mean(sum(e, 1) / 4, 3)).';     % BER per subcarrier
snrK = 10*log10(abs(Hk).^2) + ebn0_to_esn0(20, M, 1);
g2  = sort(abs(Hk).^2);
weak = abs(Hk).^2 <= g2(round(0.1*N));           % the 10 % weakest subcarriers
fprintf('\nFixed channel, Eb/N0 = 20 dB: %.0f %% of the bit errors sit on the 10 %% weakest subcarriers\n', ...
        100 * sum(berK(weak)) / sum(berK));

%% 5. CP overhead
fprintf('\nCP overhead (N = %d)\n', N);
for c = [72 144 256]
    fprintf('  Ncp = %3d (%5.2f us): rate x %.3f, energy loss %.2f dB, max delay spread covered %.2f us\n', ...
            c, c/fs*1e6, N/(N+c), 10*log10((N+c)/N), c/fs*1e6);
end

%% 6. Plot
figure('Name', 'P05 Cyclic Prefix FDE', 'Position', [40 60 1300 800]);

% (a) what the CP does in time
subplot(2, 2, 1);
xs = ofdm_mod(X(:, 1:2), Ncp);
plot(0:numel(xs)-1, real(xs), 'Color', [0.6 0.6 0.6]); hold on;
for s = 0:1
    seg = s*(N+Ncp) + (0:Ncp-1);
    plot(seg, real(xs(seg+1)), 'r', 'LineWidth', 1.4);                 % CP
    plot(seg + N, real(xs(seg+1+N)), 'y', 'LineWidth', 1.4);          % copied tail
end
hold off; grid on; xlim([0 2*(N+Ncp)]);
xlabel('Sample'); ylabel('Re\{x[n]\}');
title('CP (red) = copy of the symbol tail (yellow)');

% (b) per-subcarrier gain and BER
subplot(2, 2, 2);
yyaxis left
plot((0:N-1)*df/1e6, snrK, 'LineWidth', 1.2); ylabel('Subcarrier SNR (dB)');
yyaxis right
nz = berK > 0;                                    % plot only subcarriers with errors
semilogy((find(nz)-1)*df/1e6, berK(nz), '.', 'MarkerSize', 8); ylabel('BER per subcarrier (only k with errors)');
grid on; xlabel('Subcarrier frequency (MHz)');
title('Errors concentrate on faded subcarriers');

% (c) BER comparison
subplot(2, 2, 3);
Ef = 0:0.1:40;
semilogy(Ef, berawgn(Ef, 'qam', M), ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2); hold on;
semilogy(Ef, berfading(Ef, 'qam', M, 1), 'LineWidth', 1.3);
semilogy(EbList, berO, 'o', 'LineWidth', 1.4);
semilogy(EbList, berS, 's-', 'LineWidth', 1.4); hold off;
grid on; ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)'); ylabel('BER');
title('16-QAM over Vehicular A, 15.36 MHz');
legend('AWGN', 'flat Rayleigh theory', 'OFDM + CP, one-tap', 'single carrier, one-tap', ...
       'Location', 'southwest');

% (d) equalized constellation at 20 dB
subplot(2, 2, 4);
Zs = Z(:, 1:20);
plot(real(Zs(:)), imag(Zs(:)), '.', 'MarkerSize', 3); hold on;
plot(real(X(:, 1)), imag(X(:, 1)), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
axis equal; grid on; xlim([-2 2]); ylim([-2 2]);
xlabel('I'); ylabel('Q');
title('After Y_k / H_k, E_b/N_0 = 20 dB');

%% 7. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P05_cyclic_prefix_fde.png'), 'Resolution', 150);
