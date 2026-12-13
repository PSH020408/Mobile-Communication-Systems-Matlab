%% P1_3_stbc.m
% Author : PARK, SEHO
% Task   : Homework 3 - Problem 1 (3)
%
% Objective
%   Use the Alamouti space-time block code (2 transmit antennas, no CSI at
%   the transmitter) instead of MRT and compare with MRT and MRC.
%
% Theoretical background (lecture note 5, p.20-21)
%   - Each antenna sends with half the power (total power 1).
%   - Combined output: (|h1|^2 + |h2|^2)/sqrt(2) s + noise -> SNR = rho ||h||^2 / 2
%   - Same diversity order 2 as MRT/MRC (same slope), but no array gain:
%     the transmitter does not know h, so the two signals do not add
%     coherently -> curve shifted 3 dB to the right.
%   - 2 x 2 Alamouti: SNR = rho ||H||_F^2 / 2, diversity order 4.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);
addpath(fullfile(thisDir, '..', 'Part1_DigitalComm', 'Step03_Modulation'));
addpath(fullfile(thisDir, '..', 'Part5_MIMO', 'Step03_TxDiversity'));
rng(303);

%% 1. Simulation
snr = 0:2:30;
B = zeros(5, numel(snr));  T = B;
B(1, :) = mimo_ber_sim('mrc', snr, struct('NR', 1));            T(1, :) = ber_mrc_theory(1, snr);
B(2, :) = mimo_ber_sim('mrc', snr, struct('NR', 2));            T(2, :) = ber_mrc_theory(2, snr);
B(3, :) = mimo_ber_sim('mrt', snr, struct('NT', 2));            T(3, :) = ber_mrc_theory(2, snr);
B(4, :) = mimo_ber_sim('alamouti', snr, struct('NR', 1));       T(4, :) = ber_mrc_theory(2, snr - 10*log10(2));
B(5, :) = mimo_ber_sim('alamouti', snr, struct('NR', 2));       T(5, :) = ber_mrc_theory(4, snr - 10*log10(2));
names = {'1 x 1', '1 x 2 MRC', '2 x 1 MRT', '2 x 1 Alamouti', '2 x 2 Alamouti'};
fprintf('Alamouti vs MRT / MRC: BER\n');
fprintf('  SNR  |'); fprintf(' %-14s |', names{:}); fprintf('\n');
for k = 1:2:numel(snr)
    fprintf('  %2d   |', snr(k));  fprintf('    %.2e    |', B(:, k));  fprintf('\n');
end
x = @(r) interp1(log10(r(~isnan(r))), snr(~isnan(r)), -3);
fprintf('SNR at BER 1e-3: MRT %.2f dB, Alamouti %.2f dB -> gap %.2f dB (theory 3.01 dB)\n', ...
        x(B(3, :)), x(B(4, :)), x(B(4, :)) - x(B(3, :)));

%% 2. Plot
figure('Name', 'HW3 P1(3) Alamouti', 'Position', [60 100 650 480]);
plot_ber(snr, B, T, names, 'Alamouti STBC vs MRT / MRC');
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_3_stbc.png'), 'Resolution', 150);

function plot_ber(snr, B, T, names, ttl)
% Markers: simulation, lines: theory (same colour).
    cl = lines(size(B, 1));
    for i = 1:size(B, 1)
        semilogy(snr, B(i, :), 'o', 'Color', cl(i, :), 'LineWidth', 1.3); hold on;
    end
    for i = 1:size(T, 1)
        semilogy(snr, T(i, :), '-', 'Color', cl(i, :), 'LineWidth', 1.2, 'HandleVisibility', 'off');
    end
    hold off; grid on; ylim([1e-6 0.5]);
    xlabel('SNR (dB)'); ylabel('BER'); title(ttl);
    legend(names, 'Location', 'southwest');
end
