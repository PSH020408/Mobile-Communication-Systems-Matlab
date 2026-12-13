%% P01_path_loss.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 1 / 7 - Path Loss (Friis law and log-distance model)
%
% Objective
%   Implement the free-space (Friis) and log-distance path loss models and
%   quantify how the loss depends on distance, carrier frequency, antenna
%   gain and the propagation environment (path loss exponent n).
%
% Why this practice?
%   Path loss is the first number in every link budget: it decides how
%   far a base station can reach. 5G moves from sub-6 GHz to mmWave, and
%   the frequency term of the Friis law explains why mmWave links need
%   high-gain (beamforming) antennas to reach the same distance.
%
% Theoretical background
%   - Friis: Pr/Pt = Gt Gr (lambda / (4 pi d))^2, lambda = c/fc.
%     -> loss grows with d^2 and with fc^2: +6 dB per doubling of either.
%   - Log-distance: PL(d) = PL_F(d0) + 10 n log10(d/d0).
%     n = 2 in free space, 2.7-4 urban cellular, 3-5 shadowed urban,
%     1.6-1.8 in-building LOS, 4-6 obstructed in-building (lecture p.11).

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));                        % Part 2
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm'))); % Part 1

%% 1. Parameters
fcList = [0.9e9 3.5e9 28e9];          % LTE band, 5G FR1 (3.5 GHz), 5G FR2 (28 GHz)
d      = logspace(0, 4, 400);         % 1 m ... 10 km

%% 2. Sanity check against the engineering formula
% FSPL[dB] = 20 log10(d[km]) + 20 log10(f[MHz]) + 32.45
PL_own = friis_pathloss(1e3, 2.4e9);
PL_ref = 20*log10(1) + 20*log10(2400) + 32.45;
fprintf('FSPL at 1 km, 2.4 GHz : %.2f dB (engineering formula %.2f dB)\n', PL_own, PL_ref);

%% 3. Scaling laws
fprintf('\nScaling laws (free space)\n');
fprintf('  distance x2  : +%.2f dB\n', friis_pathloss(200, 3.5e9) - friis_pathloss(100, 3.5e9));
fprintf('  distance x10 : +%.2f dB\n', friis_pathloss(1000, 3.5e9) - friis_pathloss(100, 3.5e9));
fprintf('  frequency x2 : +%.2f dB\n', friis_pathloss(100, 7e9) - friis_pathloss(100, 3.5e9));
dPL = friis_pathloss(100, 28e9) - friis_pathloss(100, 3.5e9);
fprintf('  28 GHz vs 3.5 GHz : +%.2f dB  (= 20 log10(8))\n', dPL);

% antenna gain needed at 28 GHz to match 3.5 GHz (Gt = Gr = G each)
Gneed = dPL / 2;
fprintf('  -> 28 GHz needs Gt = Gr = %.1f dBi to match 3.5 GHz with 0 dBi antennas\n', Gneed);
fprintf('     (an array of about %d elements per side, since gain ~ 10 log10(N))\n', ceil(10^(Gneed/10)));

%% 4. Log-distance model for different environments (3.5 GHz)
nList   = [1.7 2 2.7 3.5 4 5];
envName = {'in-building LOS', 'free space', 'urban (low)', 'urban (typ.)', ...
           'urban (high)', 'shadowed urban'};
fprintf('\nPath loss at 3.5 GHz, d0 = 1 m\n');
fprintf('   n   | environment       |  100 m  |  500 m  |  1 km\n');
for i = 1:numel(nList)
    fprintf('  %.1f  | %-17s | %5.1f   | %5.1f   | %5.1f  dB\n', nList(i), envName{i}, ...
            logdist_pathloss([100 500 1000], 3.5e9, nList(i)));
end

% received power example: Pt = 46 dBm (40 W base station), urban n = 3.5
Pt_dBm = 46;
fprintf('\nReceived power, Pt = %d dBm, n = 3.5 : ', Pt_dBm);
fprintf('%.1f dBm @100 m, %.1f dBm @500 m, %.1f dBm @1 km\n', ...
        Pt_dBm - logdist_pathloss([100 500 1000], 3.5e9, 3.5));

%% 5. Plot
figure('Name', 'P01 Path Loss', 'Position', [40 100 1450 450]);

% (a) free-space loss vs distance for three carrier frequencies
subplot(1, 3, 1);
for f = fcList
    semilogx(d, friis_pathloss(d, f), 'LineWidth', 1.4); hold on;
end
hold off; grid on;
xlabel('Distance d (m)'); ylabel('Path loss (dB)');
title('Free-space path loss (Friis)');
legend(compose('f_c = %.1f GHz', fcList/1e9), 'Location', 'southeast');

% (b) log-distance model, different exponents
subplot(1, 3, 2);
for i = 1:numel(nList)
    semilogx(d, logdist_pathloss(d, 3.5e9, nList(i)), 'LineWidth', 1.4); hold on;
end
hold off; grid on; ylim([40 260]);
xlabel('Distance d (m)'); ylabel('Path loss (dB)');
title('Log-distance model, f_c = 3.5 GHz');
legend(compose('n = %.1f', nList), 'Location', 'northwest');

% (c) 28 GHz with antenna gain vs 3.5 GHz without
subplot(1, 3, 3);
semilogx(d, Pt_dBm - friis_pathloss(d, 3.5e9), 'LineWidth', 1.6); hold on;
for G = [0 10 Gneed]
    semilogx(d, Pt_dBm - friis_pathloss(d, 28e9, G, G), '--', 'LineWidth', 1.4);
end
hold off; grid on;
xlabel('Distance d (m)'); ylabel('Received power (dBm)');
title('Antenna gain compensates the f_c^2 loss');
legend('3.5 GHz, G_t = G_r = 0 dBi', '28 GHz, 0 dBi', '28 GHz, 10 dBi', ...
       sprintf('28 GHz, %.1f dBi', Gneed), 'Location', 'southwest');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P01_path_loss.png'), 'Resolution', 150);
