%% P2_2_isi_with_cp.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 2 (2)
%
% Objective
%   Same 6-tap channel with CP (Ncp = 32): constellation versus timing offset.
%
% Theoretical background
%   - The channel spreads each block by L - 1 = 5 samples, which eats the
%     first 5 samples of the CP. The window is free of ISI only if it starts
%     inside the remaining part:  -(Ncp - L + 1) <= tau <= 0  ->  [-27, 0].
%   - Inside that range the received block is the CIRCULAR convolution:
%       Y_k = H_k X_k exp(j 2 pi k tau / N)
%     every subcarrier is scaled / rotated by H_k and by the timing ramp, so
%     the constellation is smeared, but no information is lost.
%   - tau > 0 or tau < -27: ISI + ICI that no one-tap processing removes.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% Channel of Problem 2: 6 sample-spaced taps (0 ... 5 samples)
ch = 10.^(-[0 1 9 10 15 20]/10);

%% 1. Offsets
offs = [-32 -27 -16 0 1 4 16];
R = cell(1, numel(offs));
for i = 1:numel(offs)
    R{i} = ofdm_offset_lab(struct('Ncp', 32, 'offset', offs(i), 'ch', ch));
end

%% 2. Check Y_k = H_k X_k exp(j 2 pi k tau / N) inside the safe range
k  = (0:127).';
Hk = fft(ch(:), 128);
fprintf('6-tap channel, CP on: max |Y_k - H_k X_k e^{j2pi k tau/N}|\n');
for i = 1:numel(offs)
    model = Hk .* R{i}.X .* exp(1j*2*pi*k*offs(i)/128);
    fprintf('  tau = %+3d : %.1e\n', offs(i), max(abs(R{i}.Y(:) - model(:))));
end

%% 3. Plot
figure('Name', 'HW2 P2(2)', 'Position', [30 120 1500 330]);
show_offset_grid(R, offs, {'CP on'}, 'Problem 2 (2): 6-tap channel, CP = 32, no compensation');
exportgraphics(gcf, fullfile(thisDir, 'fig_P2_2_isi_with_cp.png'), 'Resolution', 150);
