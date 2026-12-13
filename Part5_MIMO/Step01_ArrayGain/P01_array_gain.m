%% P01_array_gain.m
% Author : PARK, SEHO
% Part   : Part 5. MIMO
% Step   : 1 / 6 - Array Gain (beamforming)
%
% Objective
%   Show the array gain of the lecture: combining N antennas coherently
%   concentrates energy in a desired direction, raises the SNR by a factor
%   of N, and can also place a null in an undesired direction.
%
% Why this practice?
%   Array gain is the first of the three MIMO gains (lecture p.5, p.11-14).
%   It needs channel (or direction) knowledge to choose the weights, and it
%   is the reason mmWave systems use large arrays (Part 2, Step 1).
%
% Theoretical background
%   - Steering vector a(theta): a_n = e^{j 2 pi d n sin(theta)}, d = lambda/2
%   - Beam pattern with weights w: G(theta) = |w^H a(theta)|^2 / ||w||^2
%     w = a(theta_0)  ->  G(theta_0) = N  (array gain 10 log10 N dB)
%   - Coherent combining: signal amplitudes add (N^2 in power), noise powers
%     add (N) -> output SNR = N x per-antenna SNR
%   - Null steering: project a(theta_0) onto the space orthogonal to the
%     interferer a(theta_i) -> G(theta_i) = 0 (destructive superposition)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
rng(1);

%% 1. Beam patterns toward 30 degrees
th    = -90:0.1:90;
Nlist = [1 2 4 8];
th0   = 30;
G = zeros(numel(Nlist), numel(th));
for i = 1:numel(Nlist)
    w = ula_steering(Nlist(i), th0);
    G(i, :) = abs(w' * ula_steering(Nlist(i), th)).^2 / (w' * w);
end
fprintf('Beam gain toward %d deg (array gain)\n', th0);
for i = 1:numel(Nlist)
    [~, k] = min(abs(th - th0));
    fprintf('  N = %d : %.2f = %5.2f dB (theory 10 log10 N = %5.2f dB)\n', Nlist(i), ...
            G(i, k), 10*log10(G(i, k)), 10*log10(Nlist(i)));
end

%% 2. Null steering: desired 0 deg, interferer 40 deg (N = 4)
N  = 4;  thD = 0;  thI = 40;
aD = ula_steering(N, thD);  aI = ula_steering(N, thI);
wMF   = aD;                                       % plain beamformer
wNull = (eye(N) - aI*aI'/(aI'*aI)) * aD;          % remove the component toward the interferer
pat = @(w) abs(w' * ula_steering(N, th)).^2 / (w' * w);
gMF = pat(wMF);  gNull = pat(wNull);
[~, kD] = min(abs(th - thD));  [~, kI] = min(abs(th - thI));
fprintf('\nNull steering, N = %d\n', N);
fprintf('  matched beam : desired %5.2f dB, interferer %6.1f dB\n', 10*log10(gMF(kD)), 10*log10(gMF(kI)));
fprintf('  null steering: desired %5.2f dB, interferer %6.1f dB\n', 10*log10(gNull(kD)), 10*log10(max(gNull(kI), 1e-30)));

%% 3. Measured SNR gain of coherent combining (AWGN, known direction)
snrDb = 0;  K = 1e5;
fprintf('\nCoherent combining, per-antenna SNR %d dB\n', snrDb);
gainMeas = zeros(size(Nlist));
for i = 1:numel(Nlist)
    Ni = Nlist(i);
    s  = qam_mapper(info_source(2*K), 4).';                 % 1-by-K QPSK
    a  = ula_steering(Ni, th0);
    n  = sqrt(10^(-snrDb/10)/2) * (randn(Ni, K) + 1j*randn(Ni, K));
    r  = a * s + n;                                         % N antennas
    z  = (a' * r) / Ni;                                     % combine, normalize the gain
    snrOut = mean(abs(s).^2) / mean(abs(z - s).^2);
    gainMeas(i) = 10*log10(snrOut) - snrDb;
    fprintf('  N = %d : output SNR %5.2f dB -> gain %5.2f dB (theory %5.2f dB)\n', ...
            Ni, 10*log10(snrOut), gainMeas(i), 10*log10(Ni));
end

%% 4. Plot
figure('Name', 'P01 Array Gain', 'Position', [40 100 1450 450]);

subplot(1, 3, 1);
plot(th, 10*log10(max(G, 1e-4)), 'LineWidth', 1.3);
grid on; xlim([-90 90]); ylim([-30 12]);
xlabel('Direction \theta (deg)'); ylabel('Beam gain (dB)');
title(sprintf('Beam toward %d^\\circ: peak = 10 log_{10} N', th0));
legend(compose('N = %d', Nlist), 'Location', 'southwest');

subplot(1, 3, 2);
plot(th, 10*log10(max(gMF, 1e-4)), 'LineWidth', 1.3); hold on;
plot(th, 10*log10(max(gNull, 1e-4)), 'LineWidth', 1.3);
xline([thD thI], ':', {'desired', 'interferer'}, 'Color', [0.6 0.6 0.6]); hold off;
grid on; xlim([-90 90]); ylim([-40 10]);
xlabel('Direction \theta (deg)'); ylabel('Beam gain (dB)');
title(sprintf('N = %d: constructive / destructive superposition', N));
legend('matched beam', 'null toward interferer', 'Location', 'southwest');

subplot(1, 3, 3);
plot(Nlist, gainMeas, 'o', 'LineWidth', 1.5, 'MarkerSize', 8); hold on;
nn = linspace(1, 8, 100);
plot(nn, 10*log10(nn), 'LineWidth', 1.3); hold off;
grid on; xlabel('Number of antennas N'); ylabel('SNR gain (dB)');
title('Coherent combining: SNR x N');
legend('measured', '10 log_{10} N', 'Location', 'southeast');

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P01_array_gain.png'), 'Resolution', 150);
