%% P2_3_isi_compensation.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 2 (3)
%
% Objective
%   Turn on the compensation (timing phase ramp + division by H_k) and find
%   for which offsets the symbols are received correctly.
%
% Theoretical background
%   - Inside the ISI-free range [-(Ncp - L + 1), 0] = [-27, 0] the block is a
%     circular convolution -> one complex multiplication per subcarrier
%     restores X_k exactly (this is why OFDM needs only a one-tap equalizer).
%   - Without CP, or outside the range, the residual ISI/ICI is not of the
%     form H_k X_k, so the one-tap equalizer leaves a cloud.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% Channel of Problem 2: 6 sample-spaced taps (0 ... 5 samples)
ch = 10.^(-[0 1 9 10 15 20]/10);

%% 1. Offsets
offs = [-32 -28 -27 -16 0 1 8];
R = cell(2, numel(offs));
for i = 1:numel(offs)
    R{1, i} = ofdm_offset_lab(struct('Ncp', 0,  'offset', offs(i), 'ch', ch, 'comp', true, 'eq', true));
    R{2, i} = ofdm_offset_lab(struct('Ncp', 32, 'offset', offs(i), 'ch', ch, 'comp', true, 'eq', true));
end
fprintf('6-tap channel, phase compensation + one-tap equalizer: SIR [dB]\n');
fprintf('  tau | CP off | CP on\n');
for i = 1:numel(offs)
    fprintf('  %+3d | %6.1f | %6.1f\n', offs(i), R{1, i}.sirDb, R{2, i}.sirDb);
end

%% 2. Plot
figure('Name', 'HW2 P2(3)', 'Position', [30 80 1500 600]);
show_offset_grid(R, offs, {'CP off', 'CP on'}, 'Problem 2 (3): 6-tap channel, compensation + equalizer');
exportgraphics(gcf, fullfile(thisDir, 'fig_P2_3_isi_compensation.png'), 'Resolution', 150);
