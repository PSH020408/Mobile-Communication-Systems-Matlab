%% P01_source.m
% Author : PARK, SEHO
% Part   : Part 1. Digital Communication System
% Step   : 1 / 9 - Information Source
%
% Objective
%   Generate a random binary sequence that will be the input of the whole
%   Tx -> Channel -> Rx link built in the following steps.
%
% Why this practice?
%   A link-level simulation always starts from known transmitted bits.
%   At the end of the chain, the detected bits are compared with these
%   bits to measure the bit error rate (BER). A fixed random seed makes
%   every result reproducible.
%
% Theoretical background
%   A digital source emits a sequence of symbols S(k). Source coding maps
%   the symbols into a bit stream {b_i} [bits/s]. An ideal source coder
%   removes all redundancy, so its output bits are modeled as
%   i.i.d. Bernoulli(1/2):  P(b = 0) = P(b = 1) = 1/2.
%   For N such bits, the fraction of ones has
%       mean = 1/2,   standard deviation = 1 / (2*sqrt(N)).

clear; close all; clc;      % clear variables, close figures, clear command window

%% 0. Path setup
% Add every Step folder of Part 1 to the MATLAB path, so that functions
% made in earlier steps (e.g. info_source.m in Step01) can be called here.
thisDir = fileparts(mfilename('fullpath'));    % folder of this script
if isempty(thisDir), thisDir = pwd; end         % fallback when run by section
addpath(genpath(fullfile(thisDir, '..')));      % '..' = parent folder (Part1)

%% 1. Parameters
numBits = 1e5;              % number of bits (1e5 = 100,000)
seed    = 2026;             % random seed for reproducibility

%% 2. Generate bits
bits = info_source(numBits, seed);

%% 3. Check statistics against theory
numOnes   = sum(bits);                  % count of 1s
numZeros  = numBits - numOnes;          % count of 0s
pOne_sim  = numOnes / numBits;          % measured P(b = 1)
pOne_th   = 0.5;                        % theoretical P(b = 1)
std_th    = 1 / (2*sqrt(numBits));      % theoretical std of the fraction

fprintf('Number of bits       : %d\n', numBits);
fprintf('Number of 0s / 1s    : %d / %d\n', numZeros, numOnes);
fprintf('P(b=1) simulated     : %.4f\n', pOne_sim);
fprintf('P(b=1) theory        : %.4f (std %.4f)\n', pOne_th, std_th);
fprintf('Deviation / std      : %.2f  (|value| < 3 is normal)\n', ...
        (pOne_sim - pOne_th) / std_th);

%% 4. Plot
figure('Name', 'P01 Information Source', 'Position', [100 100 900 350]);

% (a) first 32 bits as a binary waveform
subplot(1, 2, 1);
n = 32;
stairs(0:n, [bits(1:n); bits(n)], 'LineWidth', 1.5);   % repeat last bit to close the plot
ylim([-0.2 1.2]); xlim([0 n]);
xlabel('Bit index'); ylabel('Bit value');
title(sprintf('First %d bits', n));
grid on;

% (b) number of 0s and 1s
subplot(1, 2, 2);
bar([0 1], [numZeros numOnes], 0.5);
hold on;
yline(numBits/2, 'r--', 'N/2 (theory)', 'LineWidth', 1.2);
hold off;
xlabel('Bit value'); ylabel('Count');
title(sprintf('Bit histogram (N = %d)', numBits));
grid on;

%% 5. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P01_source.png'), 'Resolution', 150);
