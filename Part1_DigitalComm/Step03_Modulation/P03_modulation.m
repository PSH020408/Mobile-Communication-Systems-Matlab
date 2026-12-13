%% P03_modulation.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 3 / 9 - Modulation (Gray-mapped M-QAM)
%
% Objective
%   Map the coded bits of Step 2 to complex QAM symbols, for M = 4, 16, 64,
%   using the Gray mapping and normalization of 3GPP NR.
%
% Why this practice?
%   Modulation decides how many bits one symbol carries. Sending more bits
%   per symbol raises the data rate at the same symbol rate, but packs the
%   constellation points closer together, which makes detection harder
%   (shown later in Steps 7 and 9). Gray mapping is used so that the most
%   likely symbol error causes only a single bit error.
%
% Theoretical background
%   - Modulation order M = 2^R, where R = log2(M) bits per symbol.
%   - Square M-QAM: R/2 bits on the in-phase (I) axis and R/2 bits on the
%     quadrature (Q) axis, each axis being a uniform sqrt(M)-PAM.
%   - Unnormalized levels are {+-1, +-3, ..., +-(sqrt(M)-1)}; the average
%     energy is 2(M-1)/3, so dividing by sqrt(2(M-1)/3) gives E|s|^2 = 1.
%   - Gray mapping: nearest neighbours differ in exactly one bit.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));

%% 1. Parameters
Mlist = [4 16 64];

%% 2. Constellation of each M and property checks
fprintf('   M | bits/sym | norm. factor | avg power | Gray OK | same set as qammod\n');
fprintf('-----+----------+--------------+-----------+---------+-------------------\n');

const = cell(1, numel(Mlist));       % cell array: a container that can hold
labels = cell(1, numel(Mlist));      % arrays of different sizes

for idx = 1:numel(Mlist)
    M = Mlist(idx);
    R = log2(M);

    % every possible R-bit pattern, one per row: b0 b1 ... b(R-1)
    bitTable = dec2bin(0:M-1, R) - '0';                 % M-by-R
    pts = qam_mapper(reshape(bitTable.', [], 1), M);    % M-by-1 symbols

    % (a) average power
    Pavg = mean(abs(pts).^2);

    % (b) Gray check: every pair of nearest neighbours differs in 1 bit
    Dist  = abs(pts - pts.');                           % M-by-M distances
    dmin  = min(Dist(Dist > 1e-9));
    [r, c] = find(abs(Dist - dmin) < 1e-9);             % neighbour pairs
    hd    = sum(xor(bitTable(r,:), bitTable(c,:)), 2);  % Hamming distances
    grayOK = all(hd == 1);

    % (c) same point set as the toolbox QAM (labels differ, points are equal)
    pts_tb = qammod((0:M-1).', M, 'UnitAveragePower', true);
    sameSet = all(ismembertol([real(pts) imag(pts)], ...
                              [real(pts_tb) imag(pts_tb)], 1e-9, 'ByRows', true));

    fprintf('%4d | %8d | 1/sqrt(%2d)   | %9.4f | %7s | %s\n', ...
            M, R, 2*(M-1)/3, Pavg, mat2str(grayOK), mat2str(sameSet));

    const{idx}  = pts;
    labels{idx} = cellstr(char(bitTable + '0'));        % '0000', '0001', ...
end

%% 3. Check against the 3GPP 16QAM formula (lecture p.25)
% d = 1/sqrt(10) * [ (1-2b0)(2-(1-2b2)) + j (1-2b1)(2-(1-2b3)) ]
b = dec2bin(0:15, 4) - '0';
d_3gpp = ((1-2*b(:,1)).*(2-(1-2*b(:,3))) + 1j*(1-2*b(:,2)).*(2-(1-2*b(:,4)))) / sqrt(10);
fprintf('\n16QAM matches 3GPP formula : %s\n', mat2str(max(abs(d_3gpp - const{2})) < 1e-12));

%% 4. Modulate the coded bit stream of Step 2
P = [1 1 0; 0 1 1; 1 0 1];
[G, ~] = lbc_matrices(P);                      % ~ ignores the 2nd output (H)
bits      = info_source(3e4, 2026);
codedBits = channel_encoder(bits, G);          % 60000 coded bits

fprintf('\nCoded bits: %d\n', numel(codedBits));
for M = Mlist
    s = qam_mapper(codedBits, M);
    fprintf('  %2d-QAM -> %5d symbols, measured avg power = %.4f\n', ...
            M, numel(s), mean(abs(s).^2));
end

%% 5. Plot constellations with bit labels
figure('Name', 'P03 Modulation', 'Position', [50 100 1350 460]);
fs = [12 9 6];                                 % label font size for each M
for idx = 1:numel(Mlist)
    subplot(1, 3, idx);
    pts = const{idx};
    plot(real(pts), imag(pts), 'o', 'MarkerSize', 6, 'LineWidth', 1.5);
    hold on;
    text(real(pts), imag(pts) + 0.06*(idx==1) + 0.035*(idx>1), labels{idx}, ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
         'FontSize', fs(idx));
    xline(0, ':'); yline(0, ':');
    hold off;
    axis equal; grid on;
    lim = 1.35 * max(abs(real(pts)));
    xlim([-lim lim]); ylim([-lim lim]);
    xlabel('In-phase (I)'); ylabel('Quadrature (Q)');
    title(sprintf('%d-QAM  (%d bits/symbol)', Mlist(idx), log2(Mlist(idx))));
end

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P03_modulation.png'), 'Resolution', 150);
