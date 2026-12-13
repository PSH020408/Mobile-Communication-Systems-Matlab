%% P02_orthogonality.m
% Author : PARK, SEHO
% Part   : Part 3. OFDM
% Step   : 2 / 5 - Orthogonality of Subcarriers
%
% Objective
%   Verify the orthogonality principle of OFDM in continuous and discrete
%   time, show that the subcarrier spectra overlap without interfering,
%   compare the bandwidth with conventional FDM, and measure the ICI that
%   appears when the subcarrier spacing is not exactly 1/T.
%
% Why this practice?
%   Orthogonality is what lets OFDM overlap its subcarriers (lecture
%   p.13-19) and save bandwidth compared with FDM. It is also fragile:
%   a spacing error - in practice a carrier frequency offset (Note 4) -
%   immediately creates inter-carrier interference.
%
% Theoretical background
%   - (1/T) int_0^T e^{j2pi(k-l)t/T} dt = delta[k - l]            (p.14)
%   - Discrete: (1/N) sum_n e^{j2pi(k-l)n/N} = delta[k - l]        (p.15)
%     -> the DFT matrix F satisfies F^H F = N I
%   - Spectrum of one subcarrier (rectangular in time): T sinc((f - k/T) T)
%     -> its peak lies on the zeros of all the others.
%   - Null-to-null bandwidth for N subcarriers:
%       FDM (no overlap, spacing 2/T): about 2N/T,  OFDM: (N + 1)/T

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(genpath(fullfile(thisDir, '..')));
addpath(genpath(fullfile(thisDir, '..', '..', 'Part1_DigitalComm')));

%% 1. Continuous-time orthogonality (numerical integration)
N = 8;
G1  = subcarrier_gram(N, 1.0);
G09 = subcarrier_gram(N, 0.9);
offd = @(G) max(abs(G - diag(diag(G))), [], 'all');
fprintf('Continuous time, N = %d subcarriers\n', N);
fprintf('  spacing 1/T   : max |G - I| = %.1e\n', max(abs(G1 - eye(N)), [], 'all'));
fprintf('  spacing 0.9/T : max off-diagonal |G| = %.3f  (ICI)\n', offd(G09));

%% 2. Discrete-time orthogonality: DFT matrix
Nd = 64;
n  = (0:Nd-1).';
F  = exp(-1j*2*pi*n*n.'/Nd);                    % DFT matrix (lecture p.22)
fprintf('\nDiscrete time, N = %d\n', Nd);
fprintf('  max |F''F / N - I| = %.1e\n', max(abs(F'*F/Nd - eye(Nd)), [], 'all'));

%% 3. ICI vs spacing error
spacing = 0.8:0.005:1.2;
ici = zeros(size(spacing));
for i = 1:numel(spacing)
    G = subcarrier_gram(16, spacing(i));
    % total interference power on one subcarrier from all the others
    ici(i) = 10*log10(sum(abs(G(8, [1:7 9:16])).^2) / abs(G(8, 8))^2);
end
fprintf('\nICI power on a middle subcarrier (16 subcarriers)\n');
for sp = [0.95 0.99 1.01 1.05]
    fprintf('  spacing %.2f/T : %.1f dB\n', sp, ici(abs(spacing - sp) < 1e-9));
end

%% 4. FDM vs OFDM bandwidth (PSD of a random-data signal)
Nsc = 16;  sps = 64;  numSym = 400;
M   = 4;
t   = (0:sps-1).' / sps;                        % one symbol of duration T = 1
psd = cell(1, 2);
sp  = [2 1];                                    % FDM spacing 2/T, OFDM spacing 1/T
for c = 1:2
    fk  = ((0:Nsc-1) - (Nsc-1)/2) * sp(c) / 1;  % centered around 0
    E   = exp(1j*2*pi*t*fk);                    % sps-by-Nsc
    x   = zeros(sps*numSym, 1);
    for s = 1:numSym
        X = qam_mapper(info_source(Nsc*log2(M)), M);
        x((s-1)*sps + (1:sps)) = E * X;         % sum of modulated subcarriers
    end
    [psd{c}, f] = pwelch(x, rectwin(sps*8), sps*4, 4096, sps, 'centered');
end
fprintf('\n99%% occupied bandwidth, %d subcarriers (x 1/T)\n', Nsc);
fprintf('  FDM  (spacing 2/T): %.1f\n', obw(psd{1}, f));
fprintf('  OFDM (spacing 1/T): %.1f   (theory ~ N + 1 = %d null-to-null)\n', obw(psd{2}, f), Nsc + 1);

%% 5. Plot
figure('Name', 'P02 Orthogonality', 'Position', [40 60 1300 800]);

% (a) overlapping subcarrier spectra
subplot(2, 2, 1);
fx = linspace(-2, 7, 2000);
for k = 0:4
    plot(fx, sinc(fx - k), 'LineWidth', 1.3); hold on;
end
stem(0:4, ones(1, 5), 'k', 'Marker', 'none', 'LineStyle', ':', 'Color', [0.6 0.6 0.6]);
hold off; grid on; xlim([-2 7]);
xlabel('f T'); ylabel('Subcarrier spectrum (sinc)');
title('Each peak sits on the zeros of the others');

% (b) Gram matrices: orthogonal vs non-orthogonal spacing
subplot(2, 2, 2);
imagesc([abs(G1), nan(N, 1), abs(G09)]); axis image; colorbar;
set(gca, 'XTick', [N/2 N+1+N/2], 'XTickLabel', {'spacing 1/T', 'spacing 0.9/T'}, 'YTick', []);
title('|<subcarrier k, subcarrier l>|');

% (c) ICI vs spacing
subplot(2, 2, 3);
plot(spacing, ici, 'LineWidth', 1.5);
grid on; ylim([-80 0]);
xlabel('Subcarrier spacing (\times 1/T)'); ylabel('ICI power (dB)');
title('Orthogonality is lost as soon as spacing \neq 1/T');

% (d) FDM vs OFDM spectrum
subplot(2, 2, 4);
plot(f, 10*log10(psd{1}/max(psd{1})), 'LineWidth', 1.2); hold on;
plot(f, 10*log10(psd{2}/max(psd{2})), 'LineWidth', 1.2); hold off;
grid on; xlim([-24 24]); ylim([-40 3]);
xlabel('f T'); ylabel('PSD (dB)');
title(sprintf('%d subcarriers: FDM vs OFDM', Nsc));
legend(sprintf('FDM, spacing 2/T (99%% BW %.0f/T)', obw(psd{1}, f)), ...
       sprintf('OFDM, spacing 1/T (99%% BW %.0f/T)', obw(psd{2}, f)), 'Location', 'south');

%% 6. Save figure
exportgraphics(gcf, fullfile(thisDir, 'fig_P02_orthogonality.png'), 'Resolution', 150);
