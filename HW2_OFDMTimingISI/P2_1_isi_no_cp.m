%% P2_1_isi_no_cp.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 2 (1)
%
% Objective
%   Pass the OFDM signal through a 6-tap multipath channel without CP and
%   observe the constellation as the timing offset increases.
%
% Theoretical background
%   - Linear convolution with L = 6 taps: the first L - 1 = 5 samples of
%     every block contain the tail of the previous block (ISI), even at
%     tau = 0. Without CP the convolution is linear, not circular, so
%     Y_k = H_k X_k does not hold -> ICI as well.
%   - Each subcarrier is also scaled and rotated by its own H_k, so even
%     the useful part does not sit on the QPSK grid without equalization.
%   - A late window (tau > 0) adds samples of the next block -> more ISI/ICI.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% Channel of Problem 2: 6 sample-spaced taps (0 ... 5 samples)
ch = 10.^(-[0 1 9 10 15 20]/10);

%% 1. Offsets
offs = [0 1 2 4 8 16];
R = cell(1, numel(offs));
for i = 1:numel(offs)
    R{i} = ofdm_offset_lab(struct('Ncp', 0, 'offset', offs(i), 'ch', ch));
end
fprintf('6-tap channel, CP off\n');
fprintf('  tau | SIR raw [dB] | SIR with comp. + eq. [dB]\n');
for i = 1:numel(offs)
    rc = ofdm_offset_lab(struct('Ncp', 0, 'offset', offs(i), 'ch', ch, 'comp', true, 'eq', true));
    fprintf('  %+3d |   %6.1f     |   %6.1f\n', offs(i), R{i}.sirDb, rc.sirDb);
end

%% 2. Plot
figure('Name', 'HW2 P2(1)', 'Position', [30 120 1350 330]);
show_offset_grid(R, offs, {'CP off'}, 'Problem 2 (1): 6-tap channel, no CP, no compensation');
exportgraphics(gcf, fullfile(thisDir, 'fig_P2_1_isi_no_cp.png'), 'Resolution', 150);
