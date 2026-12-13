%% P04_fractional_cfo.m
% Author : PARK, SEHO
% Part   : Part 4. OFDM Synchronization
% Step   : 4 / 6 - Fractional CFO Estimation and Compensation (van de Beek)
%
% Objective
%   Estimate the fractional carrier frequency offset from the phase of the
%   CP correlation, compare the estimation error with a theoretical
%   approximation, and show the BER before and after compensation.
%
% Why this practice?
%   Step 2 showed that a CFO of a few percent of the subcarrier spacing is
%   already harmful for 16-QAM. The same CP correlation that gave the timing
%   in Step 3 also carries the CFO in its phase (lecture p.28), so timing
%   and frequency can be estimated together without pilots.
%
% Theoretical background
%   - r(k) = s(k) e^{j2pi eps k/N}  ->  r(k) r*(k+N) = |s(k)|^2 e^{-j2pi eps}
%     inside the CP, so  eps_hat = -angle(gamma(theta_hat)) / (2 pi),
%     unambiguous for |eps| < 0.5 (the integer part needs Step 5).
%   - Error of the phase of a sum of L = Ncp products over K symbols,
%     SNR per sample g (high-SNR approximation):
%       var(eps_hat) ~ (1/g + 1/(2 g^2)) / (4 pi^2 L K)
%   - Compensation: multiply r by e^{-j2pi eps_hat n/N} before the FFT.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part2_WirelessChannel')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part3_OFDM')));
rng(4);

%% 1. Settings
N = 1024;  Ncp = 72;  P = N + Ncp;  fs = 15.36e6;
[tauV, PdB] = pdp_model('VehA');
snrList = 0:5:30;
Klist   = [1 4 16];
trials  = 400;

%% 2. Estimation error vs SNR (timing known), AWGN and VehA
mseA = zeros(numel(Klist), numel(snrList));
mseV = zeros(1, numel(snrList));
for i = 1:numel(snrList)
    g = 10^(snrList(i)/10);
    for kk = 1:numel(Klist)
        K = Klist(kk);
        e2 = 0;
        for t = 1:trials
            cfo = 0.8*rand - 0.4;
            X = reshape(qam_mapper(info_source(N*(K+1)*2), 4), N, K+1);
            r = awgn_channel(apply_cfo(ofdm_mod(X, Ncp), cfo, N), snrList(i));
            [~, gam] = cp_sync_metric(r, N, Ncp, g);
            G = sum(gam(1 + (0:K-1)*P));                    % CP starts are known
            e2 = e2 + (-angle(G)/(2*pi) - cfo)^2;
        end
        mseA(kk, i) = e2 / trials;
    end
    e2 = 0;  K = 4;
    for t = 1:trials
        cfo = 0.8*rand - 0.4;
        X  = reshape(qam_mapper(info_source(N*(K+1)*2), 4), N, K+1);
        hc = multipath_fir(tauV, multipath_taps(PdB), fs, 2);
        r  = awgn_channel(apply_cfo(conv(ofdm_mod(X, Ncp), hc), cfo, N), snrList(i));
        [Lam, gam] = cp_sync_metric(r, N, Ncp, g);
        [~, th] = max(fold_metric(Lam, P, K));              % estimated timing
        G = sum(gam(th + (0:K-1)*P));
        e2 = e2 + (-angle(G)/(2*pi) - cfo)^2;
    end
    mseV(i) = e2 / trials;
end
gg  = 10.^(snrList/10);
mseT = (1./gg + 1./(2*gg.^2)) ./ (4*pi^2*Ncp*Klist(:));
fprintf('RMS fractional-CFO error (x subcarrier spacing)\n');
fprintf('  SNR  | K=1 sim / th   | K=4 sim / th   | K=16 sim / th  | VehA K=4 (est. timing)\n');
for i = 1:numel(snrList)
    fprintf('  %2d dB | %.4f / %.4f | %.4f / %.4f | %.4f / %.4f | %.4f\n', snrList(i), ...
            sqrt(mseA(1,i)), sqrt(mseT(1,i)), sqrt(mseA(2,i)), sqrt(mseT(2,i)), ...
            sqrt(mseA(3,i)), sqrt(mseT(3,i)), sqrt(mseV(i)));
end

%% 3. BER of 16-QAM with a CFO of 0.2: none / estimated / perfect compensation
M = 16;  cfoTrue = 0.2;  S = 10;
EbList = 0:2:22;
modes = {'no compensation', 'estimated (K = 10)', 'perfect'};
ber = zeros(3, numel(EbList));
resid = [];
for i = 1:numel(EbList)
    EsN0 = ebn0_to_esn0(EbList(i), M, 1);
    err = zeros(1, 3);  tot = 0;
    while min(err) < 300 && tot < 4e6
        bits = info_source(N*S*4);
        X = reshape(qam_mapper(bits, M), N, S);
        r = awgn_channel(apply_cfo(ofdm_mod(X, Ncp), cfoTrue, N), EsN0);
        [~, gam] = cp_sync_metric(r, N, Ncp, 10^(EsN0/10));
        cHat = -angle(sum(gam(1 + (0:S-1)*P)))/(2*pi);
        if EbList(i) == 20, resid(end+1) = cHat - cfoTrue; end %#ok<SAGROW>
        cEst = [0, cHat, cfoTrue];
        for m = 1:3
            Y = ofdm_demod(apply_cfo(r, -cEst(m), N), N, Ncp, S);
            % common phase per symbol, as a pilot-based phase tracker would remove it
            cpe = sum(Y .* conj(X), 1) ./ abs(sum(Y .* conj(X), 1));
            err(m) = err(m) + sum(ml_detector(reshape(Y ./ cpe, [], 1), M) ~= bits);
        end
        tot = tot + numel(bits);
    end
    ber(:, i) = err / tot;
end
fprintf('\n16-QAM, CFO = %.1f\n', cfoTrue);
fprintf('  Eb/N0 | no comp. | estimated | perfect\n');
for i = 1:2:numel(EbList)
    fprintf('  %2d dB | %.2e | %.2e  | %.2e\n', EbList(i), ber(1,i), ber(2,i), ber(3,i));
end
fprintf('  residual CFO at 20 dB: RMS %.4f\n', sqrt(mean(resid.^2)));

%% 4. Plot
figure('Name', 'P04 Fractional CFO', 'Position', [40 100 1400 460]);

subplot(1, 3, 1);
for kk = 1:numel(Klist)
    semilogy(snrList, sqrt(mseA(kk,:)), 'o', 'LineWidth', 1.3); hold on;
end
set(gca, 'ColorOrderIndex', 1);
for kk = 1:numel(Klist)
    semilogy(snrList, sqrt(mseT(kk,:)), '-', 'LineWidth', 1.1, 'HandleVisibility', 'off');
end
semilogy(snrList, sqrt(mseV), 's--', 'LineWidth', 1.3); hold off;
grid on; xlabel('SNR (dB)'); ylabel('RMS error of \epsilon_{hat}');
title('van de Beek CFO estimate (line: theory)');
legend([compose('AWGN, K = %d symbols', Klist), {'VehA, K = 4, est. timing'}], 'Location', 'southwest');

subplot(1, 3, 2);
Ef = 0:0.1:22;
semilogy(Ef, berawgn(Ef, 'qam', M), ':', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2); hold on;
mk = {'o-', 's-', 'd-'};
for m = 1:3
    semilogy(EbList, ber(m,:), mk{m}, 'LineWidth', 1.3);
end
hold off; grid on; ylim([1e-6 1]);
xlabel('E_b/N_0 (dB)'); ylabel('BER');
title(sprintf('16-QAM with CFO \\epsilon = %.1f', cfoTrue));
legend([{'AWGN theory'}, modes], 'Location', 'southwest');

subplot(1, 3, 3);
histogram(resid, 30); grid on;
xlabel('\epsilon_{hat} - \epsilon'); ylabel('Count');
title(sprintf('Residual CFO at 20 dB (RMS %.4f)', sqrt(mean(resid.^2))));

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P04_fractional_cfo.png'), 'Resolution', 150);
