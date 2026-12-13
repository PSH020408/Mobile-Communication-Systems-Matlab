%% P09_performance.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 9 / 9 - Performance Evaluation (SER / BER vs Eb/N0)
%
% Objective
%   Run the complete link of Steps 1-8 over a range of Eb/N0 and compare
%   the simulated symbol and bit error rates with the closed-form theory.
%
% Why this practice?
%   An SER/BER curve is the standard way to judge a communication link.
%   Matching simulation and theory validates every block built so far
%   (mapping, pulse shaping, noise scaling, matched filter, detector).
%   The curves also quantify two trade-offs of the lecture: higher order
%   modulation needs more Eb/N0, and channel coding trades rate for
%   reliability.
%
% Theoretical background (AWGN, Gray-mapped square M-QAM, ML detection)
%   - Per-axis error probability (sqrt(M)-PAM):
%       P_sqrtM = 2 (1 - 1/sqrt(M)) Q( sqrt( 3/(M-1) * Es/N0 ) )
%   - Symbol error rate:  P_s = 1 - (1 - P_sqrtM)^2
%       4-QAM: P_s = 2Q(sqrt(Es/N0)) - Q(sqrt(Es/N0))^2   (lecture p.34)
%   - Bit error rate (Gray, nearest-neighbour approximation):
%       P_b ~ (4/log2 M)(1 - 1/sqrt(M)) Q( sqrt( 3 log2(M)/(M-1) * Eb/N0 ) )
%     Exact values: berawgn(EbN0, 'qam', M).
%   - Hard-decision (n,k) code correcting t errors, channel BER p:
%       P_b,info ~ (1/n) sum_{j=t+1}^{n} j C(n,j) p^j (1-p)^(n-j)
%   - Q(x) = 0.5 erfc(x / sqrt(2)).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Simulation settings
P = [1 1 0; 0 1 1; 1 0 1];
[cfg.G, cfg.H] = lbc_matrices(P);
cfg.sps       = 8;
cfg.span      = 20;             % longer than Steps 4-8 (10): see Section 6 -
                                % truncation ISI of span 10 biases 64-QAM BER by ~20 %
cfg.alpha     = 0.25;
cfg.frameBits = 36000;          % multiple of 3 (code) and of 2, 4, 6 (QAM)
cfg.minErrors = 1000;           % stop after 1000 bit errors ...
cfg.maxBits   = 1e7;            % ... or after 10 million info bits

Mlist  = [4 16 64];
EbList = {0:1:10, 0:1:14, 0:1:18};     % Eb/N0 range for each M [dB]
rng(2026);

Q = @(x) 0.5 * erfc(x / sqrt(2));

%% 2. Uncoded 4/16/64-QAM
unc = struct();
for m = 1:numel(Mlist)
    M  = Mlist(m);
    Eb = EbList{m};
    fprintf('Uncoded %d-QAM\n', M);
    for i = 1:numel(Eb)
        r = link_simulation(Eb(i), M, false, cfg);
        unc(m).ber(i) = r.ber;
        unc(m).ser(i) = r.ser;
        fprintf('  Eb/N0 = %4.1f dB : SER = %.2e, BER = %.2e (%d bits)\n', ...
                Eb(i), r.ser, r.ber, r.numBits);
        if r.bitErr < 10, break; end           % too few errors -> stop the sweep
    end
    unc(m).Eb = Eb(1:numel(unc(m).ber));
end

%% 3. Coded vs uncoded 16-QAM
M    = 16;
EbC  = 0:1:14;
fprintf('\nCoded (6,3) 16-QAM\n');
for i = 1:numel(EbC)
    r = link_simulation(EbC(i), M, true, cfg);
    cod.ber(i)   = r.ber;
    cod.berCh(i) = r.berCh;
    fprintf('  Eb/N0 = %4.1f dB : BER ch = %.2e, BER info = %.2e (%d bits)\n', ...
            EbC(i), r.berCh, r.ber, r.numBits);
    if r.bitErr < 10, break; end
end
cod.Eb = EbC(1:numel(cod.ber));

%% 4. Theory
EbF = 0:0.1:20;                                % fine grid for curves
for m = 1:numel(Mlist)
    M = Mlist(m);  R = log2(M);
    th(m).EsN0_dB = EbF + 10*log10(R);
    EsN0  = 10.^(th(m).EsN0_dB / 10);
    Psq   = 2 * (1 - 1/sqrt(M)) * Q(sqrt(3/(M-1) * EsN0));
    th(m).ser     = 1 - (1 - Psq).^2;
    th(m).berEx   = berawgn(EbF, 'qam', M);
    th(m).berApx  = 4/R * (1 - 1/sqrt(M)) * Q(sqrt(3*R/(M-1) * 10.^(EbF/10)));
end

% coded 16-QAM (hard decision, t = 1)
[k, n] = size(cfg.G);  Rc = k/n;  t = 1;
p  = berawgn(EbF + 10*log10(Rc), 'qam', 16);   % coded-bit BER (Eb per coded bit = Rc*Eb)
Pc = zeros(size(EbF));
for j = t+1:n
    Pc = Pc + j * nchoosek(n, j) * p.^j .* (1-p).^(n-j);
end
Pc = Pc / n;

%% 5. Agreement check: simulation vs theory
fprintf('\nMax deviation |sim - theory| / theory  (points with BER > 1e-4)\n');
for m = 1:numel(Mlist)
    thSer = interp1(EbF, th(m).ser,   unc(m).Eb);
    thBer = interp1(EbF, th(m).berEx, unc(m).Eb);
    sel   = unc(m).ber > 1e-4;
    fprintf('  %2d-QAM : SER %.1f %%, BER %.1f %%\n', Mlist(m), ...
            100*max(abs(unc(m).ser(sel) - thSer(sel)) ./ thSer(sel)), ...
            100*max(abs(unc(m).ber(sel) - thBer(sel)) ./ thBer(sel)));
end

% Eb/N0 needed for BER = 1e-4 (interpolation on log10(BER))
target = 1e-4;
need = @(Eb, ber) interp1(log10(ber(ber > 0)), Eb(ber > 0), log10(target));
fprintf('\nEb/N0 required for BER = 1e-4 (simulation)\n');
for m = 1:numel(Mlist)
    fprintf('  uncoded %2d-QAM : %.2f dB\n', Mlist(m), need(unc(m).Eb, unc(m).ber));
end
EbUnc16 = need(unc(2).Eb, unc(2).ber);
EbCod16 = need(cod.Eb, cod.ber);
fprintf('  coded   16-QAM : %.2f dB  -> coding gain %.2f dB\n', EbCod16, EbUnc16 - EbCod16);

%% 6. Why span = 20? Residual ISI from RRC truncation (64-QAM, Eb/N0 = 16 dB)
% The RRC pulse is cut to +-span/2 symbols, so Tx RRC * Rx RRC is not an
% exact Nyquist pulse (Step 4: residual ISI 0.0067 for span 10). 64-QAM has
% the smallest point spacing and is the first to feel it.
fprintf('\nRRC span study, 64-QAM, Eb/N0 = 16 dB (theory BER %.3e)\n', berawgn(16, 'qam', 64));
c2 = cfg;
for sp = [10 20 40]
    c2.span = sp;
    rs = link_simulation(16, 64, false, c2);
    fprintf('  span %2d : BER %.3e  -> sim/theory = %.3f\n', sp, rs.ber, rs.ber / berawgn(16, 'qam', 64));
end

%% 7. Plot
col = lines(3);
figure('Name', 'P09 Performance', 'Position', [30 80 1500 480]);

% (a) SER vs Es/N0
subplot(1, 3, 1);
for m = 1:3
    semilogy(th(m).EsN0_dB, th(m).ser, '-', 'Color', col(m,:), 'LineWidth', 1.3); hold on;
    semilogy(unc(m).Eb + 10*log10(log2(Mlist(m))), unc(m).ser, 'o', 'Color', col(m,:), ...
             'LineWidth', 1.3, 'HandleVisibility', 'off');
end
hold off; grid on; xlim([0 26]); ylim([1e-5 1]);
xlabel('E_s/N_0 (dB)'); ylabel('SER');
title('Symbol error rate (line: theory, o: sim)');
legend('4-QAM', '16-QAM', '64-QAM', 'Location', 'southwest');

% (b) BER vs Eb/N0
subplot(1, 3, 2);
for m = 1:3
    semilogy(EbF, th(m).berEx, '-', 'Color', col(m,:), 'LineWidth', 1.3); hold on;
    semilogy(unc(m).Eb, unc(m).ber, 'o', 'Color', col(m,:), 'LineWidth', 1.3, ...
             'HandleVisibility', 'off');
end
yline(target, ':', 'Color', [0.6 0.6 0.6], 'HandleVisibility', 'off');
hold off; grid on; xlim([0 20]); ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)'); ylabel('BER');
title('Bit error rate (line: theory, o: sim)');
legend('4-QAM', '16-QAM', '64-QAM', 'Location', 'southwest');

% (c) coded vs uncoded 16-QAM
subplot(1, 3, 3);
semilogy(EbF, th(2).berEx, '-', 'Color', col(2,:), 'LineWidth', 1.3); hold on;
semilogy(unc(2).Eb, unc(2).ber, 'o', 'Color', col(2,:), 'LineWidth', 1.3);
semilogy(EbF, Pc, '-', 'Color', col(3,:), 'LineWidth', 1.3);
semilogy(cod.Eb, cod.ber, 's', 'Color', col(3,:), 'LineWidth', 1.3);
semilogy(cod.Eb, cod.berCh, '--x', 'Color', [0.6 0.6 0.6]);
yline(target, ':', 'Color', [0.6 0.6 0.6], 'HandleVisibility', 'off');
hold off; grid on; xlim([0 14]); ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)'); ylabel('BER');
title('16-QAM: uncoded vs (6,3) coded');
legend('uncoded, theory', 'uncoded, sim', 'coded, approx. theory', 'coded, sim', ...
       'coded, before decoding', 'Location', 'southwest');

%% 8. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P09_performance.png'), 'Resolution', 150);
save(fullfile(thisDir, 'results_P09.mat'), 'unc', 'cod', 'Mlist', 'cfg');
