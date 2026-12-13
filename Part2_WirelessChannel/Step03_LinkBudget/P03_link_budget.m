%% P03_link_budget.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 3 / 7 - Link Budget and Coverage Design
%
% Objective
%   Use the path loss model for coverage design (lecture p.21): compute the
%   maximum allowable path loss of a 3.5 GHz downlink and the resulting cell
%   radius, including the margin needed for shadowing.
%
% Why this practice?
%   "What can we do with this path loss model? -> Coverage design!"
%   The link budget connects Part 1 (SNR required by a modulation) with
%   Part 2 (path loss + shadowing) and answers how large a cell can be.
%
% Theoretical background
%   - Noise floor: -174 dBm/Hz + 10 log10(B) + NF
%   - Sensitivity = noise floor + required SNR
%   - MAPL = EIRP + Grx - losses - sensitivity - margins
%   - Shadowing margin for an edge coverage probability P_edge:
%       M = sigma * Q^-1(1 - P_edge)
%   - Cell radius: solve PL(R) = MAPL with the log-distance model.

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. System parameters (5G NR-like downlink, urban macro)
fc     = 3.5e9;
n      = 3.5;                   % urban path loss exponent
sigma  = 8;                     % shadowing std [dB]
Pedge  = 0.90;                  % target coverage probability at the cell edge
alpha  = 0.25;                  % RRC roll-off (Part 1)
BERtgt = 1e-4;                  % uncoded BER target (Part 1, Step 9)

p.Ptx_dBm   = 46;               % 40 W base station
p.Gtx_dBi   = 17;               % sector antenna
p.Grx_dBi   = 0;                % handset
p.Lcable_dB = 2;
p.Lbody_dB  = 3;
p.BW_Hz     = 20e6;
p.NF_dB     = 7;
p.Mint_dB   = 3;

Qinv = @(x) sqrt(2) * erfcinv(2*x);
p.Mshadow_dB = sigma * Qinv(1 - Pedge);

%% 2. Required SNR for each modulation (from Part 1 theory)
Mlist = [4 16 64];
Rs    = p.BW_Hz / (1 + alpha);                     % symbol rate in 20 MHz
SNRreq = zeros(size(Mlist));  EbN0req = zeros(size(Mlist));
for i = 1:numel(Mlist)
    f = @(x) log10(berawgn(x, 'qam', Mlist(i))) - log10(BERtgt);
    EbN0req(i) = fzero(f, [0 20]);                 % solve BER(Eb/N0) = target
    SNRreq(i)  = ebn0_to_esn0(EbN0req(i), Mlist(i), 1) - 10*log10(1 + alpha);
end

%% 3. Link budget per modulation
fprintf('Downlink 3.5 GHz, BW %d MHz, n = %.1f, sigma = %d dB, P_edge = %.0f %%\n', ...
        p.BW_Hz/1e6, n, sigma, 100*Pedge);
fprintf('Shadow margin = sigma * Q^-1(%.2f) = %.2f dB\n\n', 1 - Pedge, p.Mshadow_dB);
fprintf('  M  | Eb/N0 req | SNR req | sensitivity | MAPL   | radius | rate\n');
fprintf('-----+-----------+---------+-------------+--------+--------+---------\n');
R = zeros(size(Mlist));  rate = zeros(size(Mlist));
for i = 1:numel(Mlist)
    p.SNRreq_dB = SNRreq(i);
    lb   = link_budget(p);
    R(i) = cell_radius(lb.MAPL_dB, fc, n);
    rate(i) = Rs * log2(Mlist(i));
    fprintf(' %2d  | %6.2f dB | %5.2f dB | %7.2f dBm | %5.1f dB | %4.0f m | %3.0f Mbps\n', ...
            Mlist(i), EbN0req(i), SNRreq(i), lb.sens_dBm, lb.MAPL_dB, R(i), rate(i)/1e6);
end
fprintf('\nNoise floor %.2f dBm, EIRP %.1f dBm\n', lb.noise_dBm, lb.EIRP_dBm);

%% 4. Received power along the distance (16-QAM cell)
p.SNRreq_dB = SNRreq(2);
lb16 = link_budget(p);
d    = logspace(1, 3, 200);
Pr   = lb16.EIRP_dBm + p.Grx_dBi - p.Lbody_dB - logdist_pathloss(d, fc, n);

%% 5. Plot
figure('Name', 'P03 Link Budget', 'Position', [40 100 1250 450]);

% (a) received power vs distance and the coverage limits
subplot(1, 2, 1);
semilogx(d, Pr, 'LineWidth', 1.6); hold on;
yline(lb16.sens_dBm + p.Mint_dB, '--', 'sensitivity + interference margin', 'Color', [0.6 0.6 0.6]);
yline(lb16.sens_dBm + p.Mint_dB + p.Mshadow_dB, ':', '+ shadowing margin', 'Color', [1 0.5 0.2]);
xline(R(2), ':', sprintf('R = %.0f m', R(2)), 'Color', [1 0.5 0.2]);
hold off; grid on;
xlabel('Distance (m)'); ylabel('Mean received power (dBm)');
title('16-QAM downlink: where the cell ends');

% (b) cell radius and data rate per modulation
subplot(1, 2, 2);
bar(R, 0.5);
set(gca, 'XTickLabel', compose('%d-QAM', Mlist));
for i = 1:numel(Mlist)
    text(i, R(i), sprintf('%.0f m\n%.0f Mbps', R(i), rate(i)/1e6), ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
end
ylim([0 1.3*max(R)]); grid on;
ylabel('Cell radius (m)');
title(sprintf('Radius vs rate (P_{edge} = %.0f %%)', 100*Pedge));

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P03_link_budget.png'), 'Resolution', 150);
