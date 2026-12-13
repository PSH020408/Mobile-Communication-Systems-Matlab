%% P02_channel_encoder.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 2 / 9 - Channel Encoder ((6,3) Linear Block Code)
%
% Objective
%   Implement the (6,3) linear block code of the lecture note, reproduce
%   its codeword table, and encode the bit stream generated in Step 1.
%
% Why this practice?
%   A wireless channel corrupts bits. Channel coding adds redundant
%   (parity) bits so that the receiver can detect and correct errors.
%   Building the encoder by hand shows exactly where the redundancy comes
%   from and what it costs in bandwidth (code rate k/n).
%
% Theoretical background
%   - An (n,k) block code maps each k-bit message m to an n-bit codeword
%     U = m * G (mod 2), where G is the k-by-n generator matrix.
%   - The 2^k codewords form a k-dimensional subspace of the 2^n n-tuples:
%     the all-zero word is a codeword, and the sum of any two codewords is
%     also a codeword (linearity).
%   - Systematic form: G = [P | I_k],  H = [I_(n-k) | P^T],  G*H^T = 0.
%     H is used by the decoder (Step 8) to compute the syndrome.
%   - Code rate R = k/n, redundancy (n-k)/k.
%   - Minimum distance d_min = smallest weight of a non-zero codeword;
%     the code corrects up to t = floor((d_min - 1)/2) bit errors.

clear; close all; clc;      % clear variables, close figures, clear command window

%% 0. Path setup
% Add every Step folder of Part 1 to the MATLAB path, so that functions
% made in earlier steps (e.g. info_source.m in Step01) can be called here.
thisDir = fileparts(mfilename('fullpath'));    % folder of this script
if isempty(thisDir), thisDir = pwd; end         % fallback when run by section
addpath(genpath(fullfile(thisDir, '..')));      % '..' = parent folder (Part1)

%% 1. Code definition (lecture note, p.17)
% Rows of G:  V1 = 110100,  V2 = 011010,  V3 = 101001
P = [1 1 0;
     0 1 1;
     1 0 1];                    % parity part (first 3 columns of G)

[G, H] = lbc_matrices(P);
[k, n] = size(G);

disp('Generator matrix G ='); disp(G);
disp('Parity-check matrix H ='); disp(H);

%% 2. Check G * H^T = 0 (mod 2)
GHt = mod(G * H.', 2);
fprintf('G*H^T = 0 (mod 2)       : %s\n', mat2str(all(GHt(:) == 0)));

%% 3. Codeword table: all 2^k messages
% dec2bin(0:7) gives '000','001',... ; subtracting '0' turns chars into numbers.
% fliplr makes the first bit change fastest -> same order as the lecture table.
messages  = fliplr(dec2bin(0:2^k-1) - '0');     % 8-by-3
codewords = mod(messages * G, 2);               % 8-by-6

fprintf('\n Message | Codeword\n');
fprintf('---------+---------\n');
for i = 1:2^k
    fprintf('   %s   | %s\n', sprintf('%d', messages(i,:)), sprintf('%d', codewords(i,:)));
end

% Codeword table written in the lecture note, p.17
codewords_lecture = [0 0 0 0 0 0;
                     1 1 0 1 0 0;
                     0 1 1 0 1 0;
                     1 0 1 1 1 0;
                     1 0 1 0 0 1;
                     0 1 1 1 0 1;
                     1 1 0 0 1 1;
                     0 0 0 1 1 1];
fprintf('\nMatches lecture table   : %s\n', mat2str(isequal(codewords, codewords_lecture)));

% Example on the slide: m = [1 1 0] -> U = 1*V1 + 1*V2 + 0*V3
m_ex = [1 1 0];
fprintf('Example m = 110 -> U = %s\n', sprintf('%d', mod(m_ex * G, 2)));

%% 4. Code properties
R          = k / n;
redundancy = (n - k) / k;
weights    = sum(codewords, 2);                 % number of 1s in each codeword
d_min      = min(weights(weights > 0));         % ignore the all-zero word
t          = floor((d_min - 1) / 2);

fprintf('\nCode rate R = k/n       : %d/%d = %.2f\n', k, n, R);
fprintf('Redundancy (n-k)/k      : %.0f %%\n', redundancy * 100);
fprintf('Bandwidth expansion n/k : %.1f\n', n / k);
fprintf('Minimum distance d_min  : %d\n', d_min);
fprintf('Correctable errors t    : %d bit per codeword\n', t);

%% 5. Encode the bit stream from Step 1
numBits   = 3e4;                                % multiple of k = 3
bits      = info_source(numBits, 2026);
codedBits = channel_encoder(bits, G);

fprintf('\nInfo bits  : %d\n', numel(bits));
fprintf('Coded bits : %d  (ratio %.2f = n/k)\n', numel(codedBits), numel(codedBits)/numel(bits));

%% 6. Cross-check with Communications Toolbox
codedBits_tb = encode(bits, n, k, 'linear/binary', G);
fprintf('Same as toolbox encode(): %s\n', mat2str(isequal(codedBits, codedBits_tb)));

%% 7. Plot
% Hamming distance between every pair of codewords
D = zeros(2^k);
for i = 1:2^k
    for j = 1:2^k
        D(i,j) = sum(xor(codewords(i,:), codewords(j,:)));   % number of differing bits
    end
end

labels = cellstr(num2str(messages, '%d'));      % '000', '100', ... for axis ticks
labels = strrep(labels, ' ', '');

figure('Name', 'P02 Channel Encoder', 'Position', [100 100 1000 420]);

% (a) codebook: parity bits | message bits
subplot(1, 2, 1);
imagesc(codewords); colormap(gca, [0.92 0.92 0.92; 0.15 0.45 0.80]);
hold on; xline(n-k+0.5, 'r-', 'LineWidth', 2); hold off;     % parity | message boundary
for i = 1:2^k
    for j = 1:n
        text(j, i, num2str(codewords(i,j)), 'HorizontalAlignment', 'center', ...
             'FontWeight', 'bold', 'Color', 'k');
    end
end
set(gca, 'YTick', 1:2^k, 'YTickLabel', labels, 'XTick', 1:n, ...
         'XTickLabel', {'p1','p2','p3','m1','m2','m3'});
ylabel('Message'); title('(6,3) codebook  [parity | message]');

% (b) Hamming distance matrix
subplot(1, 2, 2);
imagesc(D); colorbar;
for i = 1:2^k
    for j = 1:2^k
        if D(i,j) == 0, c = 'w'; else, c = 'k'; end    % readable text color
        text(j, i, num2str(D(i,j)), 'HorizontalAlignment', 'center', 'Color', c);
    end
end
set(gca, 'XTick', 1:2^k, 'XTickLabel', labels, 'YTick', 1:2^k, 'YTickLabel', labels);
axis square;
title(sprintf('Hamming distance between codewords (d_{min} = %d)', d_min));

%% 8. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P02_channel_encoder.png'), 'Resolution', 150);
