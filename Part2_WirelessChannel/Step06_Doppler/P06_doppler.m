%% P06_doppler.m
% Author : PARK, SEHO
% Part   : Part 2. Wireless Channel
% Step   : 6 / 7 - Doppler Shift, Doppler Spread and Coherence Time
%
% Objective
%   Show the Doppler shift of a single path, generate a time-varying
%   Rayleigh channel with the Jakes model, verify its Doppler spectrum and
%   autocorrelation against theory, and relate coherence time to user
%   speed and to the 5G NR slot length.
%
% Why this practice?
%   Mobility makes the channel change in time (lecture p.36-40). How fast
%   it changes decides how often a receiver must re-estimate the channel
%   (pilot spacing) - a design question for every mobile system.
%
% Theoretical background
%   - Single path:  f_D = (v/lambda) cos(theta)
%   - Many paths from all directions (Clarke): Doppler spread from -fd to fd,
%       S(f) = 1 / (pi fd sqrt(1 - (f/fd)^2)),  |f| < fd   (Jakes spectrum)
%       R(tau) = J0(2 pi fd tau)                          (autocorrelation)
%   - Coherence time: T0 ~ 1/fd (lecture p.40). Common refined values:
%       T0 = 9/(16 pi fd) ~ 0.179/fd  (correlation 0.5 of the envelope)
%       T0 = 0.423/fd                 (geometric mean, Rappaport)

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. Parameters
fc     = 3.5e9;
vList  = [3 60 300];                          % pedestrian, urban car, high-speed train [km/h]
fdList = doppler_shift(vList, fc);
slot   = 0.5e-3;                              % 5G NR slot at 30 kHz subcarrier spacing
rng(6);

%% 2. Coherence time table
fprintf('f_c = %.1f GHz\n', fc/1e9);
fprintf('  speed     | f_d      | 1/f_d    | 0.423/f_d | slots per T0(0.423)\n');
for i = 1:numel(vList)
    fd = fdList(i);
    fprintf('  %3d km/h  | %6.1f Hz | %6.2f ms | %6.2f ms  | %5.1f\n', ...
            vList(i), fd, 1e3/fd, 0.423e3/fd, 0.423/fd/slot);
end

%% 3. Single-path Doppler shift (baseband tone through one moving path)
fs = 20e3;  T = 0.5;  t = (0:1/fs:T-1/fs).';
thetaList = [0 60 120];
fprintf('\nSingle path, v = 300 km/h\n');
Fspec = zeros(numel(t), numel(thetaList));
for i = 1:numel(thetaList)
    fD  = doppler_shift(300, fc, thetaList(i));
    rx  = exp(1j*2*pi*fD*t);                   % received baseband tone
    X   = fftshift(abs(fft(rx)));
    fax = (-numel(t)/2 : numel(t)/2-1).' * fs/numel(t);
    [~, k] = max(X);
    Fspec(:, i) = X / max(X);
    fprintf('  theta = %3d deg : f_D theory %7.1f Hz, FFT peak %7.1f Hz\n', ...
            thetaList(i), fD, fax(k));
end

%% 4. Jakes fading: spectrum and autocorrelation (v = 60 km/h)
fd   = fdList(2);
fsJ  = 20 * fd;                                % 20 samples per Doppler period
N    = 2^14;
tJ   = (0:N-1).' / fsJ;
numReal = 200;
Pacc = 0;  Racc = 0;
maxLag = round(3/fd * fsJ);                    % 3 / fd
for k = 1:numReal
    h = jakes_fading(fd, tJ);
    [P, fJ] = pwelch(h, hann(1024), 512, 1024, fsJ, 'centered');
    Pacc = Pacc + P;
    r = xcorr(h, maxLag, 'unbiased');
    Racc = Racc + r(maxLag+1:end);
end
Pacc = Pacc / numReal;  Racc = real(Racc / numReal);
lagT = (0:maxLag).' / fsJ;
Rth  = besselj(0, 2*pi*fd*lagT);
fprintf('\nJakes model, f_d = %.0f Hz, %d realizations\n', fd, numReal);
fprintf('  max |R_sim - J0| = %.3f\n', max(abs(Racc - Rth)));
fprintf('  first zero of R: sim %.2f ms, theory 0.383/f_d = %.2f ms\n', ...
        1e3*lagT(find(Racc < 0, 1)), 1e3*2.405/(2*pi*fd));

%% 5. Plot
figure('Name', 'P06 Doppler', 'Position', [40 60 1300 800]);

% (a) single-path Doppler shift
subplot(2, 2, 1);
plot(fax, Fspec, 'LineWidth', 1.3);
xlim([-1200 1200]); grid on;
xlabel('Frequency offset (Hz)'); ylabel('Normalized |X(f)|');
title('One path at 300 km/h: f_D = f_d cos\theta');
legend(compose('\\theta = %d^\\circ', thetaList), 'Location', 'northwest');

% (b) envelope over time for three speeds
subplot(2, 2, 2);
tt = (0:1e-4:0.2).';
for i = 1:numel(vList)
    plot(tt*1e3, 20*log10(abs(jakes_fading(fdList(i), tt))), 'LineWidth', 1.1); hold on;
end
hold off; grid on; ylim([-35 10]);
xlabel('Time (ms)'); ylabel('|h(t)|^2 (dB)');
title('Rayleigh fading envelope');
legend(compose('%d km/h', vList), 'Location', 'southwest');

% (c) Doppler spectrum
subplot(2, 2, 3);
plot(fJ/fd, 10*log10(Pacc*fd), 'LineWidth', 1.3); hold on;
fn = linspace(-0.995, 0.995, 400);
plot(fn, 10*log10(1 ./ (pi*sqrt(1 - fn.^2))), 'r--', 'LineWidth', 1.3); hold off;
grid on; xlim([-1.5 1.5]); ylim([-30 10]);
xlabel('f / f_d'); ylabel('PSD (dB)');
title('Doppler spectrum (U-shaped)');
legend('simulated', 'Jakes theory', 'Location', 'south');

% (d) autocorrelation and coherence time
subplot(2, 2, 4);
plot(lagT*1e3, Racc, 'LineWidth', 1.4); hold on;
plot(lagT*1e3, Rth, 'r--', 'LineWidth', 1.3);
xline(1e3*0.423/fd, ':', 'T_0 = 0.423/f_d');
xline(1e3*slot, '--', 'NR slot 0.5 ms', 'Color', [0.6 0.6 0.6]);
hold off; grid on;
xlabel('\tau (ms)'); ylabel('R(\tau)');
title(sprintf('Autocorrelation, v = %d km/h (f_d = %.0f Hz)', vList(2), fd));
legend('simulated', 'J_0(2\pi f_d \tau)', 'Location', 'northeast');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P06_doppler.png'), 'Resolution', 150);
