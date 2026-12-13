%% P1_3_with_cp.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 1 (3)
%
% Objective
%   With a cyclic prefix (Ncp = 32), repeat Problem 1 (2) and explain the
%   effect of negative and positive timing offsets.
%
% Theoretical background
%   - -Ncp <= tau <= 0: the window still lies inside [CP + block], i.e. it is
%     a cyclic shift of the same block. A cyclic shift by tau samples is a
%     pure phase ramp in frequency:  Y_k = X_k exp(j 2 pi k tau / N).
%     The points stay on a circle of radius 1 but rotate by an angle that
%     depends on k -> the constellation looks like a ring (wrong decisions),
%     yet no energy is lost and there is no ICI.
%   - tau > 0: the window takes tau samples of the NEXT block (not protected
%     by any CP) -> ISI + ICI as in Problem 1 (2).
%   - tau < -Ncp: the window reaches the PREVIOUS block -> ISI + ICI.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% 1. Offsets
offs = [-40 -32 -16 -1 0 1 8];
R = cell(1, numel(offs));
for i = 1:numel(offs)
    R{i} = ofdm_offset_lab(struct('Ncp', 32, 'offset', offs(i)));
end

%% 2. Phase ramp check: angle(Y_k / X_k) should be 2 pi k tau / N inside the CP range
k = (0:127).';
fprintf('CP on (Ncp = 32), ideal channel\n');
fprintf('  tau | max |Y_k| - 1 | max phase error vs 2 pi k tau / N [rad] | SIR raw [dB]\n');
for i = 1:numel(offs)
    ratio = R{i}.Y(:, 2) ./ R{i}.X(:, 2);
    perr  = angle(ratio .* exp(-1j*2*pi*k*offs(i)/128));
    fprintf('  %+3d |   %.1e    |              %.1e                 |  %6.1f\n', offs(i), ...
            max(abs(abs(R{i}.Y(:, 2)) - 1)), max(abs(perr)), R{i}.sirDb);
end

%% 3. Plot
figure('Name', 'HW2 P1(3)', 'Position', [30 120 1500 330]);
show_offset_grid(R, offs, {'CP on'}, 'Problem 1 (3): CP = 32, ideal channel, no compensation');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_3_with_cp.png'), 'Resolution', 150);
