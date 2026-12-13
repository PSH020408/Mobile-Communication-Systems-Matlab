%% P03_ofdm_transceiver.m
% Author : PARK, SEHO
% Part   : Part 3. OFDM
% Step   : 3 / 5 - OFDM Transceiver with IFFT / FFT
%
% Objective
%   Build the OFDM modulator and demodulator, prove that the bank of
%   subcarrier oscillators/correlators of the lecture is exactly an
%   IFFT/FFT, compare the cost of the DFT and the FFT, and verify the BER
%   in AWGN.
%
% Why this practice?
%   Without the FFT, OFDM would need N oscillators and N correlators
%   (lecture p.20-21). The IFFT/FFT turns that into a few lines of code
%   and N log N operations, which is why OFDM became practical (p.22-25).
%
% Theoretical background
%   - x(t) = sum_k X_k e^{j2pi k t / T}; sampled at t = nT/N this is
%     N * IDFT{X}[n]. The receiver correlator (1/T) int x(t) e^{-j2pi kt/T} dt
%     becomes the DFT.
%   - Complex multiplications: DFT N^2, radix-2 FFT (N/2) log2 N.
%   - The unitary IFFT/FFT keeps the noise white with the same variance
%     on every subcarrier -> BER in AWGN = single-carrier BER (Part 1).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
rng(3);

%% 1. Oscillator / correlator bank == IFFT / FFT
N = 64;
X = qam_mapper(info_source(N*4), 16);           % one OFDM symbol, 16-QAM
n = (0:N-1).';
k = 0:N-1;
x_bank = exp(1j*2*pi*n*k/N) * X / sqrt(N);      % sum of N modulated oscillators
x_ifft = ofdm_mod(X);
X_bank = exp(-1j*2*pi*n*k/N).' * x_ifft / sqrt(N);   % correlator bank
X_fft  = ofdm_demod(x_ifft, N, 0, 1);
fprintf('Oscillator bank vs IFFT : max diff %.1e\n', max(abs(x_bank - x_ifft)));
fprintf('Correlator bank vs FFT  : max diff %.1e\n', max(abs(X_bank - X_fft)));
fprintf('Round trip X -> x -> X  : max diff %.1e\n', max(abs(X_fft - X)));

%% 2. DFT vs FFT complexity
Nlist = 2.^(6:12);
mulDFT = Nlist.^2;
mulFFT = Nlist/2 .* log2(Nlist);
tDFT = zeros(size(Nlist));  tFFT = zeros(size(Nlist));
for i = 1:numel(Nlist)
    Ni = Nlist(i);
    xi = randn(Ni, 1) + 1j*randn(Ni, 1);
    Fi = exp(-1j*2*pi*(0:Ni-1).'*(0:Ni-1)/Ni);       % DFT matrix
    tDFT(i) = timeit(@() Fi * xi);
    tFFT(i) = timeit(@() fft(xi));
end
fprintf('\n   N   | mult DFT  | mult FFT | ratio | time DFT   | time FFT\n');
for i = 1:numel(Nlist)
    fprintf(' %5d | %9d | %8d | %5.0f | %8.1f us | %6.2f us\n', Nlist(i), mulDFT(i), ...
            mulFFT(i), mulDFT(i)/mulFFT(i), 1e6*tDFT(i), 1e6*tFFT(i));
end

%% 3. BER in AWGN: OFDM = single carrier
M = 16;  N = 256;  S = 200;
EbN0 = 0:2:12;                  % up to BER ~ 1e-5 (enough errors in 2e7 bits)
ber  = zeros(size(EbN0));
for i = 1:numel(EbN0)
    err = 0;  tot = 0;
    while err < 2000 && tot < 2e7
        bits = info_source(N*S*log2(M));
        X    = reshape(qam_mapper(bits, M), N, S);
        y    = awgn_channel(ofdm_mod(X, 16), ebn0_to_esn0(EbN0(i), M, 1));
        Y    = ofdm_demod(y, N, 16, S);
        err  = err + sum(ml_detector(Y(:), M) ~= bits);
        tot  = tot + numel(bits);
    end
    ber(i) = err / tot;
end
dev = max(abs(ber - berawgn(EbN0, 'qam', M)) ./ berawgn(EbN0, 'qam', M));
fprintf('\nOFDM 16-QAM in AWGN: max deviation from single-carrier theory %.1f %%\n', 100*dev);

%% 4. Plot
figure('Name', 'P03 OFDM Transceiver', 'Position', [40 100 1450 450]);

% (a) one OFDM symbol: subcarriers add up to a noise-like waveform
subplot(1, 3, 1);
Nshow = 8;  t = linspace(0, 1, 400).';
Xs = qam_mapper(info_source(Nshow*2), 4);
comp = real(exp(1j*2*pi*t*(0:Nshow-1)) .* Xs.');
plot(t, comp, ':', 'LineWidth', 1); hold on;
plot(t, sum(comp, 2), 'LineWidth', 2); hold off;
grid on; xlabel('t / T'); ylabel('Re\{x(t)\}');
title(sprintf('%d QPSK subcarriers and their sum', Nshow));

% (b) DFT vs FFT
subplot(1, 3, 2);
loglog(Nlist, mulDFT, 'o-', 'LineWidth', 1.4); hold on;
loglog(Nlist, mulFFT, 's-', 'LineWidth', 1.4); hold off;
grid on; xlabel('N'); ylabel('Complex multiplications');
title('DFT N^2 vs FFT (N/2) log_2N');
legend('DFT', 'FFT', 'Location', 'northwest');

% (c) BER in AWGN
subplot(1, 3, 3);
Ef = 0:0.1:14;
semilogy(Ef, berawgn(Ef, 'qam', M), 'LineWidth', 1.4); hold on;
semilogy(EbN0, ber, 'o', 'LineWidth', 1.4); hold off;
grid on; ylim([1e-6 1]);
xlabel('E_b/N_0 (dB)'); ylabel('BER');
title('16-QAM: OFDM over AWGN = single carrier');
legend('single-carrier theory', 'OFDM sim (N = 256)', 'Location', 'southwest');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P03_ofdm_transceiver.png'), 'Resolution', 150);
