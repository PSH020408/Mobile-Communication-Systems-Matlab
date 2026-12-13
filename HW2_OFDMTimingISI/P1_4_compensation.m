%% P1_4_compensation.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 1 (4)
%
% Objective
%   Turn the phase compensation  Y_k exp(-j 2 pi k tau / N)  on and check
%   for which offsets the symbols are received correctly, with and without CP.
%
% Theoretical background
%   - The compensation undoes exactly the phase ramp of a CYCLIC shift.
%   - CP on and -Ncp <= tau <= 0: the shift is cyclic -> perfect recovery.
%   - Otherwise (no CP, or tau outside the range) the window contains part
%     of another block. That interference is not a phase ramp, so it cannot
%     be removed; only the rotation is corrected and a cloud remains with
%     SIR = a^2 / (1 - a^2), a = (N - e)/N, e = samples outside the safe range.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% 1. Offsets, CP off and CP on
offs = [-40 -32 -16 -1 0 1 8];
R = cell(2, numel(offs));  T0 = cell(1, numel(offs));  T1 = T0;
for i = 1:numel(offs)
    R{1, i} = ofdm_offset_lab(struct('Ncp', 0,  'offset', offs(i), 'comp', true));
    T0{i}   = ofdm_offset_lab(struct('Ncp', 0,  'offset', offs(i), 'comp', true, 'nBlk', 200));
    T1{i}   = ofdm_offset_lab(struct('Ncp', 32, 'offset', offs(i), 'comp', true, 'nBlk', 200));
    R{2, i} = ofdm_offset_lab(struct('Ncp', 32, 'offset', offs(i), 'comp', true));
end

%% 2. Table with theory
fprintf('With phase compensation, ideal channel: SIR [dB] (sim over 200 blocks / theory)\n');
fprintf('  tau |    CP off       |    CP on (32)\n');
for i = 1:numel(offs)
    e0 = abs(offs(i));                                   % no CP: every sample outside
    e1 = max(offs(i), 0) + max(-offs(i) - 32, 0);        % CP: only beyond [-32, 0]
    th = @(e) min(10*log10(((128 - e)/128)^2 / max(1 - ((128 - e)/128)^2, eps)), 100);
    fprintf('  %+3d | %6.1f / %6.1f | %6.1f / %6.1f\n', offs(i), T0{i}.sirDb, th(e0), T1{i}.sirDb, th(e1));
end
fprintf('  (100 dB = exact recovery, the value is clipped)\n');

%% 3. Plot
figure('Name', 'HW2 P1(4)', 'Position', [30 80 1500 600]);
show_offset_grid(R, offs, {'CP off', 'CP on'}, 'Problem 1 (4): with phase compensation, ideal channel');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_4_compensation.png'), 'Resolution', 150);
