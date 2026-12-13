%% P08_channel_decoder.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 8 / 9 - Channel Decoder (Syndrome Decoding)
%
% Objective
%   Decode the (6,3) linear block code with a syndrome look-up table,
%   reproduce the error-correction example of the lecture note, and
%   measure how much the decoder reduces the bit errors of the link.
%
% Why this practice?
%   Step 2 added redundancy; this step is where it pays off. Counting
%   errors per codeword shows exactly what a d_min = 3 code can and
%   cannot do. Comparing coded and uncoded links also shows that a gain
%   at the SAME received SNR is not automatically a gain at the SAME
%   energy per information bit (Eb/N0), because the parity bits cost energy.
%
% Theoretical background
%   - Received word r = U + e. Since U H^T = 0, the syndrome
%     S = r H^T = e H^T depends only on the error pattern.
%   - Syndrome decoding: pick the minimum-weight e with that syndrome
%     (coset leader), then U_hat = r + e_hat.
%   - d_min = 3 -> every single error is corrected (t = 1); with two or
%     more errors the decoder picks a wrong codeword.
%   - Hard-decision word error probability with channel bit error rate p:
%     P_w = 1 - (1-p)^n - n p (1-p)^(n-1)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Code (Step 2)
P = [1 1 0; 0 1 1; 1 0 1];
[G, H] = lbc_matrices(P);
[k, n] = size(G);
Rc = k / n;

%% 2. Syndrome look-up table (lecture p.18)
[leaders, syn] = syndrome_table(H);
fprintf('Error pattern | Syndrome\n');
fprintf('--------------+---------\n');
[~, order] = sort(sum(leaders, 2));            % show by weight like the lecture
for i = order.'
    fprintf('    %s     |   %s\n', sprintf('%d', leaders(i,:)), sprintf('%d', syn(i,:)));
end
fprintf('(syndrome 111: three weight-2 patterns share it - 100010, 010001,\n');
fprintf(' 001100. The lecture lists 010001; any of them is an equally valid choice.)\n');

%% 3. Lecture example: U = 101110 sent, r = 001110 received
U = [1 0 1 1 1 0];
r = [0 0 1 1 1 0];
S = mod(r * H.', 2);
eHat = leaders(S * [4; 2; 1] + 1, :);
Uhat = mod(r + eHat, 2);
fprintf('\nLecture example\n');
fprintf('  r = %s -> S = %s -> e_hat = %s -> U_hat = %s (sent %s) : %s\n', ...
        sprintf('%d', r), sprintf('%d', S), sprintf('%d', eHat), ...
        sprintf('%d', Uhat), sprintf('%d', U), mat2str(isequal(Uhat, U)));

%% 4. Exhaustive test: all codewords x all 1- and 2-bit error patterns
msgs = fliplr(dec2bin(0:2^k-1) - '0');
C    = mod(msgs * G, 2);
okW  = zeros(1, 2);  totW = zeros(1, 2);
for w = 1:2
    pos = nchoosek(1:n, w);
    for c = 1:size(C, 1)
        for i = 1:size(pos, 1)
            e = zeros(1, n);  e(pos(i,:)) = 1;
            mHat = channel_decoder(mod(C(c,:) + e, 2).', G, H);
            okW(w)  = okW(w) + isequal(mHat.', msgs(c,:));
            totW(w) = totW(w) + 1;
        end
    end
end
fprintf('\nExhaustive test\n');
fprintf('  1-bit errors corrected : %d / %d\n', okW(1), totW(1));
fprintf('  2-bit errors corrected : %d / %d  (only when the pattern is the chosen leader)\n', ...
        okW(2), totW(2));

%% 5. Full link: 16-QAM over AWGN, Eb/N0 = 10 dB
M = 16;  sps = 8;  span = 10;  alpha = 0.25;  EbN0_dB = 10;
h    = rrc_pulse(alpha, span, sps);
bits = info_source(3e4, 2026);

% helper: Steps 3-7 (modulate, shape, AWGN, matched filter, ML detect)
link = @(txBits, EsN0) ml_detector(rx_matched_filter( ...
          awgn_channel(pulse_shaper(qam_mapper(txBits, M), h, sps), EsN0), ...
          h, sps, numel(txBits)/log2(M)), M);

% (a) coded link
rng(1);
codedBits    = channel_encoder(bits, G);
EsN0_coded   = ebn0_to_esn0(EbN0_dB, M, Rc);
codedHat     = link(codedBits, EsN0_coded);
[bitsHat, nCorr] = channel_decoder(codedHat, G, H);

% (b) uncoded link at the SAME Eb/N0 (all symbol energy goes to info bits)
rng(1);
EsN0_unc     = ebn0_to_esn0(EbN0_dB, M, 1);
bitsHat_unc  = link(bits, EsN0_unc);

ber_ch   = mean(codedHat ~= codedBits);           % before decoding
ber_dec  = mean(bitsHat  ~= bits);                % after decoding
ber_unc  = mean(bitsHat_unc ~= bits);

% theory for the decoded word error rate from the measured channel BER
p    = ber_ch;
Pw   = 1 - (1-p)^n - n*p*(1-p)^(n-1);
errW = sum(reshape(codedHat ~= codedBits, n, []), 1);   % errors per codeword

fprintf('\n16-QAM link, Eb/N0 = %d dB\n', EbN0_dB);
fprintf('  coded   : Es/N0 = %.2f dB\n', EsN0_coded);
fprintf('    BER before decoding (channel) : %.4f\n', ber_ch);
fprintf('    BER after  decoding (info)    : %.4f   (%d codewords corrected)\n', ber_dec, nCorr);
fprintf('    word error rate  sim / theory : %.4f / %.4f\n', mean(errW >= 2), Pw);
fprintf('  uncoded : Es/N0 = %.2f dB\n', EsN0_unc);
fprintf('    BER                           : %.4f\n', ber_unc);

%% 6. Plot
figure('Name', 'P08 Channel Decoder', 'Position', [100 100 1150 430]);

% (a) number of bit errors per codeword
subplot(1, 2, 1);
cnt = histcounts(errW, -0.5:1:n+0.5);
bar(0:n, cnt); set(gca, 'YScale', 'log');
grid on; xlabel('Bit errors in one 6-bit codeword'); ylabel('Number of codewords');
title('Errors per codeword before decoding');
text(1, cnt(2), '  corrected', 'VerticalAlignment', 'bottom', 'Color', [0.3 0.8 0.3]);
text(2, cnt(3), '  decoding fails', 'VerticalAlignment', 'bottom', 'Color', [1 0.4 0.4]);

% (b) BER comparison
subplot(1, 2, 2);
vals = [ber_ch ber_dec ber_unc];
bar(1:3, vals); set(gca, 'YScale', 'log');
set(gca, 'XTick', 1:3, 'XTickLabel', {'coded, before dec.', 'coded, after dec.', 'uncoded'});
for i = 1:3
    text(i, vals(i), sprintf('%.4f', vals(i)), 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'bottom');
end
grid on; ylabel('BER'); ylim([1e-4 1e-1]);
title(sprintf('16-QAM, E_b/N_0 = %d dB', EbN0_dB));

%% 7. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P08_channel_decoder.png'), 'Resolution', 150);
