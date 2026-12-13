%% P05_coherence_bandwidth.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 5 / 7 - Delay Spread and Coherence Bandwidth
%
% Objective
%   Compute delay spread and coherence bandwidth of the Pedestrian A and
%   Vehicular A channels, verify the frequency correlation by Monte Carlo,
%   and find the symbol rate at which a single-carrier link without an
%   equalizer breaks down.
%
% Why this practice?
%   "Selectivity of a channel depends on the coherence bandwidth and the
%   symbol duration" (lecture p.29-30). Sweeping the signal bandwidth Bs
%   against Bc turns this rule into a curve, and shows quantitatively why
%   wideband systems need equalizers or OFDM (Note 3).
%
% Theoretical background
%   - RMS delay spread tau_rms = sqrt( E[tau^2] - E[tau]^2 ) over the PDP.
%   - Frequency correlation R(df) = sum P_l e^{j 2 pi df tau_l} (Fourier
%     transform of the PDP). Coherence bandwidth:
%       |R| = 0.9  ->  Bc ~ 1 / (50 tau_rms)
%       |R| = 0.5  ->  Bc ~ 1 / (5  tau_rms)   (Rappaport, rules of thumb)
%   - Flat fading: Bs << Bc (Ts >> tau);  selective: Bs > Bc (Ts < tau).
%     Here Bs = 1/Ts = Rs as in the lecture.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. Parameters
names = {'PedA', 'VehA'};
cfg.sps = 8;  cfg.span = 10;  cfg.alpha = 0.25;
M       = 16;
rng(5);

%% 2. Delay spread and coherence bandwidth
df = linspace(0, 20e6, 200001);
fprintf('Model | mean delay | rms delay | Bc(0.9) exact / rule | Bc(0.5) exact / rule\n');
fprintf('------+------------+-----------+----------------------+---------------------\n');
Bc50 = zeros(1, 2);                % rule-of-thumb Bc = 1/(5 tau_rms), used for normalization
for m = 1:2
    [tau, PdB] = pdp_model(names{m});
    [tm, tr]   = delay_spread(tau, PdB);
    R    = abs(freq_correlation(df, tau, PdB));
    b90  = first_crossing(df, R, 0.9);
    b50  = first_crossing(df, R, 0.5);
    Bc50(m) = 1/(5*tr);
    fprintf(' %s | %6.0f ns  | %5.0f ns  | %7s / %5.0f kHz  | %7s / %5.0f kHz\n', ...
            names{m}, tm*1e9, tr*1e9, khz(b90), 1/(50*tr)/1e3, khz(b50), 1/(5*tr)/1e3);
end
fprintf('(PedA: one dominant path -> |R| never falls to 0.5, the channel stays correlated)\n');

%% 3. Monte Carlo check of the frequency correlation (Vehicular A)
[tau, PdB] = pdp_model('VehA');
dfMC = linspace(0, 3e6, 61);
numReal = 5000;
acc = zeros(size(dfMC));  pw = 0;
for k = 1:numReal
    g  = multipath_taps(PdB);
    H0 = multipath_freq_response(0, tau, g);
    Hd = multipath_freq_response(dfMC, tau, g);
    acc = acc + H0 .* conj(Hd);
    pw  = pw + abs(H0)^2;
end
Rmc = abs(acc / pw);
Rth = abs(freq_correlation(dfMC, tau, PdB));
fprintf('\nVehA frequency correlation: max |MC - theory| = %.3f (%d realizations)\n', ...
        max(abs(Rmc - Rth)), numReal);

%% 4. Symbol-rate sweep: when does the channel become selective?
RsList  = logspace(4, log10(2e7), 16);          % 10 kBd ... 20 MBd
numReal = 60;
numSym  = 1000;
SIR = zeros(2, numel(RsList));
for m = 1:2
    [tau, PdB] = pdp_model(names{m});
    for i = 1:numel(RsList)
        sig = 0;  isi = 0;
        for k = 1:numReal
            s = qam_mapper(info_source(4*numSym), M);
            [r, ~, h1] = singlecarrier_multipath(s, tau, multipath_taps(PdB), RsList(i), cfg);
            sig = sig + abs(h1)^2;                         % received signal power
            isi = isi + abs(h1)^2 * mean(abs(r - s).^2);   % ISI power (before 1/h1 scaling)
        end
        % ratio of AVERAGES: dividing each realization by its own gain first
        % would let the few deeply faded realizations dominate the result
        SIR(m, i) = 10*log10(sig / isi);
    end
end

% SIR needed so that ISI alone keeps 16-QAM at BER 1e-4 (treat ISI as noise)
EsN0req = ebn0_to_esn0(fzero(@(x) log10(berawgn(x, 'qam', M)) + 4, [5 20]), M, 1);
fprintf('\n16-QAM needs Es/N0 = %.1f dB for BER 1e-4 -> ISI must stay below that\n', EsN0req);
for m = 1:2
    i = find(SIR(m, :) < EsN0req, 1);
    fprintf('  %s : one-tap receiver fails above about %.0f kBd (Bs/Bc50 = %.2f)\n', ...
            names{m}, RsList(i)/1e3, RsList(i)/Bc50(m));
end

%% 5. Plot
figure('Name', 'P05 Coherence Bandwidth', 'Position', [40 100 1450 450]);

% (a) frequency correlation functions
subplot(1, 3, 1);
dfp = linspace(0, 6e6, 2000);
for m = 1:2
    [tau, PdB] = pdp_model(names{m});
    plot(dfp/1e6, abs(freq_correlation(dfp, tau, PdB)), 'LineWidth', 1.4); hold on;
end
plot(dfMC/1e6, Rmc, 'o', 'MarkerSize', 4);
yline([0.9 0.5], ':', {'0.9', '0.5'}, 'Color', [0.6 0.6 0.6]);
hold off; grid on; ylim([0 1.05]);
xlabel('\Deltaf (MHz)'); ylabel('|R(\Deltaf)|');
title('Frequency correlation');
legend('PedA', 'VehA', 'VehA Monte Carlo', 'Location', 'northeast');

% (b) SIR vs symbol rate
subplot(1, 3, 2);
semilogx(RsList/1e6, SIR, 'o-', 'LineWidth', 1.4); hold on;
yline(EsN0req, '--', '16-QAM, BER 10^{-4}', 'Color', [0.6 0.6 0.6]);
hold off; grid on;
xlabel('Symbol rate R_s = B_s (MBd)'); ylabel('Signal-to-ISI ratio (dB)');
title('One-tap receiver over multipath');
legend('PedA', 'VehA', 'Location', 'southwest');

% (c) same data against Bs / Bc -> both models collapse onto one trend
subplot(1, 3, 3);
for m = 1:2
    semilogx(RsList/Bc50(m), SIR(m, :), 'o-', 'LineWidth', 1.4); hold on;
end
xline(1, ':', 'B_s = B_c', 'Color', [0.6 0.6 0.6]);
yline(EsN0req, '--', 'Color', [0.6 0.6 0.6]);
hold off; grid on;
xlabel('B_s / B_c   (B_c = 1/(5\tau_{rms}))'); ylabel('Signal-to-ISI ratio (dB)');
title('Selectivity is set by B_s / B_c');
legend('PedA', 'VehA', 'Location', 'southwest');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P05_coherence_bandwidth.png'), 'Resolution', 150);

%% Local functions
function b = first_crossing(x, R, level)
% First x at which R falls to 'level'; NaN if it never does in the range.
    k = find(R <= level, 1);
    if isempty(k), b = NaN; else, b = x(k); end
end

function str = khz(b)
% Format a bandwidth in kHz, or '-' when it does not exist.
    if isnan(b), str = '-'; else, str = sprintf('%.0f', b/1e3); end
end
