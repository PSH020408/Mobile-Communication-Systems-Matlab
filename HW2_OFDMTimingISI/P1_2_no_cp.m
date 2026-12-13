%% P1_2_no_cp.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 1 (2)
%
% Objective
%   Without a cyclic prefix, observe the received QPSK constellation for
%   timing offsets tau < 0 (window too early) and tau > 0 (too late), and
%   explain why the symbols are not received correctly.
%
% Theoretical background
%   - Without CP the window of block b always contains |tau| samples of a
%     neighbouring block (previous block for tau < 0, next block for tau > 0).
%   - The N - |tau| samples of the wanted block are no longer a full cycle
%     of the subcarriers -> the subcarriers lose orthogonality:
%       wanted gain a = (N - |tau|)/N  (plus a phase ramp 2 pi k tau / N),
%       the rest of the power (1 - a^2) becomes ISI + ICI.
%   - The larger |tau|, the larger the interference; the sign of tau only
%     changes the direction of the phase ramp and which neighbour leaks in.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% 1. Offsets
offs = [-8 -4 -1 0 1 4 8];
R = cell(1, numel(offs));
for i = 1:numel(offs)
    R{i} = ofdm_offset_lab(struct('Ncp', 0, 'offset', offs(i)));
end

%% 2. Same offsets after removing only the phase ramp (to separate the two effects)
fprintf('CP off, ideal channel\n');
fprintf('  tau | SIR raw [dB] | SIR after phase removal [dB] | theory a^2/(1-a^2) [dB]\n');
for i = 1:numel(offs)
    rc = ofdm_offset_lab(struct('Ncp', 0, 'offset', offs(i), 'comp', true, 'nBlk', 200));
    a  = (128 - abs(offs(i)))/128;
    fprintf('  %+3d |   %6.1f     |          %6.1f              |   %6.1f\n', offs(i), R{i}.sirDb, ...
            rc.sirDb, min(10*log10(a^2/(1 - a^2 + eps)), 100));
end

%% 3. Plot
figure('Name', 'HW2 P1(2)', 'Position', [30 120 1500 330]);
show_offset_grid(R, offs, {'CP off'}, 'Problem 1 (2): no CP, ideal channel, no compensation');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_2_no_cp.png'), 'Resolution', 150);
