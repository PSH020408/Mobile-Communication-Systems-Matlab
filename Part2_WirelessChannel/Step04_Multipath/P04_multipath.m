%% P04_multipath.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 4 / 7 - Multipath Channel: frequency-flat vs frequency-selective
%
% Objective
%   Build a tapped-delay-line multipath channel from standard power delay
%   profiles, look at its frequency response, and send the Part 1 16-QAM
%   waveform through it at a low and a high symbol rate.
%
% Why this practice?
%   The lecture asks why a single path without delay has no impact, and
%   whether a given channel is frequency selective (p.26-31). The answer
%   depends on the channel AND on the signal: the same channel is flat for
%   a narrowband signal and selective for a wideband one. Running the Part 1
%   receiver (which has no equalizer) through the channel shows the
%   consequence directly as inter-symbol interference.
%
% Theoretical background
%   - h(t) = sum_l alpha_l e^{j theta_l} delta(t - tau_l)
%     H(f) = sum_l alpha_l e^{j theta_l} e^{-j 2 pi f tau_l}
%   - Y(f) = H(f) X(f): if H(f) is constant over the signal bandwidth the
%     channel only scales/rotates the signal (flat fading, one-tap fix);
%     otherwise different spectral components are distorted differently
%     (frequency-selective fading -> ISI in time).
%   - Flat if Ts >> delay spread (Bs << Bc), selective if Ts < delay spread.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. Parameters
cfg.sps = 8;  cfg.span = 10;  cfg.alpha = 0.25;
M      = 16;
RsList = [100e3 1e6 5e6];        % narrowband ... wideband symbol rates
rng(4);

[tauP, PdbP] = pdp_model('PedA');
[tauV, PdbV] = pdp_model('VehA');
gP = multipath_taps(PdbP);
gV = multipath_taps(PdbV);

%% 2. Single path: only a complex gain (lecture p.26)
s = qam_mapper(info_source(8000, 1), M);
[~, evm1] = singlecarrier_multipath(s, 0, 0.7*exp(1j*pi/5), 5e6, cfg);
[~, evm2] = singlecarrier_multipath(s, 1.3e-6, 0.7*exp(1j*pi/5), 5e6, cfg);
fprintf('Single-path channel, 5 Mbaud (EVM after one-tap correction)\n');
fprintf('  no delay        : %.2f %%\n', evm1);
fprintf('  delay 1.3 us    : %.2f %%  (a pure delay is just a time shift once timing is synchronized)\n', evm2);
fprintf('  (1.07 %% = RRC truncation floor of Part 1)\n');

%% 3. Two-path ... multipath: EVM vs symbol rate
fprintf('\nEVM after one-tap correction (noiseless, ISI only)\n');
fprintf('  Rs        | PedA    | VehA\n');
evmP = zeros(size(RsList));  evmV = zeros(size(RsList));
rV   = cell(size(RsList));
for i = 1:numel(RsList)
    [~, evmP(i)]     = singlecarrier_multipath(s, tauP, gP, RsList(i), cfg);
    [rV{i}, evmV(i)] = singlecarrier_multipath(s, tauV, gV, RsList(i), cfg);
    fprintf('  %4.1f MBd | %5.2f %% | %5.2f %%\n', RsList(i)/1e6, evmP(i), evmV(i));
end

%% 4. Plot
figure('Name', 'P04 Multipath', 'Position', [40 60 1300 800]);

% (a) power delay profiles
subplot(2, 2, 1);
stem(tauP*1e6, PdbP, 'filled', 'LineWidth', 1.4); hold on;
stem(tauV*1e6, PdbV, 'LineWidth', 1.4); hold off;
grid on; xlim([-0.2 2.8]); ylim([-25 3]);
xlabel('Delay \tau (\mus)'); ylabel('Average power (dB)');
title('Power delay profiles (ITU-R)');
legend('Pedestrian A', 'Vehicular A', 'Location', 'northeast');

% (b) one realization of |H(f)|
subplot(2, 2, 2);
f = linspace(-10e6, 10e6, 2001);
plot(f/1e6, 20*log10(abs(multipath_freq_response(f, tauP, gP))), 'LineWidth', 1.3); hold on;
plot(f/1e6, 20*log10(abs(multipath_freq_response(f, tauV, gV))), 'LineWidth', 1.3);
for i = 1:numel(RsList)                            % mark the signal bandwidths
    xline([-1 1]*(1 + cfg.alpha)*RsList(i)/2/1e6, ':', 'Color', [0.6 0.6 0.6], ...
          'HandleVisibility', 'off');
end
hold off; grid on; ylim([-30 10]);
xlabel('Frequency (MHz)'); ylabel('|H(f)|^2 (dB)');
title('Channel frequency response (dotted: signal bandwidths)');
legend('Pedestrian A', 'Vehicular A', 'Location', 'southwest');

% (c)-(d) 16-QAM after the Vehicular A channel, narrowband vs wideband
show = [1 3];
for k = 1:2
    subplot(2, 2, 2 + k);
    r = rV{show(k)};
    plot(real(r), imag(r), '.', 'MarkerSize', 5); hold on;
    plot(real(s), imag(s), 'r+', 'MarkerSize', 10, 'LineWidth', 1.5); hold off;
    axis equal; grid on; xlim([-1.8 1.8]); ylim([-1.8 1.8]);
    xlabel('I'); ylabel('Q');
    title(sprintf('VehA, R_s = %.1f MBd: EVM %.1f %% (%s)', RsList(show(k))/1e6, ...
          evmV(show(k)), ternary(evmV(show(k)) < 5, 'flat', 'selective')));
end

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P04_multipath.png'), 'Resolution', 150);

%% Local function
function out = ternary(cond, a, b)
% Return a if cond is true, otherwise b (small helper for titles).
    if cond, out = a; else, out = b; end
end
