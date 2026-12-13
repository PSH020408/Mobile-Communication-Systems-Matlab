%% P01_single_carrier_limits.m
% Author : PARK, SEHO
% Part   : Part 3. OFDM
% Step   : 1 / 5 - Limitations of Single-Carrier Transmission
%
% Objective
%   Show the two limits of single-carrier transmission that motivate OFDM:
%   (1) the Nyquist condition ties the symbol period to the bandwidth, so
%       sending faster than the pulse allows creates ISI, and
%   (2) over a multipath channel the ISI length grows with the data rate,
%       and the equalizer complexity grows exponentially with it.
%
% Why this practice?
%   "Bandwidth is money, complexity of receiver is also money" (lecture
%   p.7). Putting numbers on both limits explains why every wideband
%   standard since Wi-Fi and LTE splits the band into many slow subcarriers.
%
% Theoretical background
%   - y(t_n) = a_n p(0) + sum_{n' ~= n} a_n' p((n - n')T)   (lecture p.5)
%   - Nyquist: p(nT) = delta[n]  <=>  sum_k P(f - k/T) = T
%     2W < 1/T: impossible, 2W = 1/T: sinc (brick wall), 2W > 1/T: e.g.
%     raised cosine with bandwidth W = (1 + alpha) / (2T)
%   - Multipath with maximum excess delay tau_max: every received symbol is
%     mixed with L - 1 = ceil(tau_max / T) previous symbols. An optimal
%     sequence detector (MLSE / Viterbi) needs M^(L-1) trellis states.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));

%% 1. Nyquist pulses: zero ISI only at t = nT
alphaList = [0 0.25 0.5 1];
ratio     = 0.6:0.01:1.2;
EVM = zeros(numel(alphaList), numel(ratio));
for a = 1:numel(alphaList)
    for r = 1:numel(ratio)
        EVM(a, r) = nyquist_isi(alphaList(a), ratio(r));
    end
end
fprintf('Residual ISI (EVM) when symbols are sent every T'' = ratio x T\n');
fprintf('  alpha | T''/T = 0.8 | 0.9     | 1.0     | 1.1\n');
for a = 1:numel(alphaList)
    fprintf('  %.2f  | %6.1f %%   | %6.1f %% | %6.2f %% | %6.1f %%\n', alphaList(a), ...
            EVM(a, abs(ratio - 0.8) < 1e-9), EVM(a, abs(ratio - 0.9) < 1e-9), ...
            EVM(a, abs(ratio - 1.0) < 1e-9), EVM(a, abs(ratio - 1.1) < 1e-9));
end

%% 2. Multipath: ISI length and equalizer complexity vs symbol rate
[tauV, ~] = pdp_model('VehA');
tauMax = max(tauV);                              % 2.51 us
Rs   = logspace(4, log10(30e6), 200);            % 10 kBd ... 30 MBd
L    = ceil(tauMax * Rs) + 1;                    % symbols spanned by the channel
logStates = (L - 1) * log10(4);                  % QPSK MLSE: 4^(L-1) states

fprintf('\nVehicular A (tau_max = %.2f us), QPSK\n', tauMax*1e6);
fprintf('  symbol rate | ISI length L | MLSE states 4^(L-1)\n');
for r = [24e3 270e3 3.84e6 15.36e6]               % GSM-like ... LTE 20 MHz sampling rate
    l = ceil(tauMax * r) + 1;
    fprintf('  %8.2f MBd |   %3d        |   10^%.1f\n', r/1e6, l, (l-1)*log10(4));
end
Nsub = 1024;  Rsub = 15.36e6 / Nsub;             % OFDM: 1024 subcarriers share the rate
fprintf('  OFDM, 1024 subcarriers at %.0f kBd each: L = %d per subcarrier\n', ...
        Rsub/1e3, ceil(tauMax * Rsub) + 1);

%% 3. Plot
figure('Name', 'P01 Single-Carrier Limits', 'Position', [40 100 1450 450]);

% (a) sum of sinc pulses: every pulse is zero at the other sampling instants
subplot(1, 3, 1);
t = -4:0.01:8;
a = [1 -1 1 1 -1];                               % 5 BPSK symbols at t = 0..4
y = zeros(size(t));
for n = 0:4
    pn = a(n+1) * sinc(t - n);
    plot(t, pn, ':', 'LineWidth', 1); hold on;
    y = y + pn;
end
plot(t, y, 'LineWidth', 2);
stem(0:4, a, 'filled', 'LineWidth', 1.4);
hold off; grid on; xlim([-3 7]);
xlabel('t / T'); ylabel('Amplitude');
title('2W = 1/T: sinc pulses, zero ISI at t = nT');

% (b) ISI when transmitting faster (or slower) than the pulse allows
subplot(1, 3, 2);
plot(ratio, EVM, 'LineWidth', 1.4);
xline(1, ':', 'Color', [0.6 0.6 0.6]);
grid on; ylim([0 60]);
xlabel('Symbol period T'' / T'); ylabel('ISI (EVM, %)');
title('Faster signaling with the same pulse -> ISI');
legend(compose('\\alpha = %.2f', alphaList), 'Location', 'north');

% (c) ISI length and MLSE complexity over Vehicular A
subplot(1, 3, 3);
yyaxis left
semilogx(Rs/1e6, L, 'LineWidth', 1.6);
ylabel('ISI length L (symbols)');
yyaxis right
semilogx(Rs/1e6, logStates, 'LineWidth', 1.6);
ylabel('log_{10}(MLSE states), QPSK');
xline(15.36, ':', 'LTE 20 MHz', 'Color', [0.6 0.6 0.6]);
grid on; xlabel('Symbol rate (MBd)');
title('Vehicular A: equalizer complexity explodes');

%% 4. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P01_single_carrier_limits.png'), 'Resolution', 150);
