%% P1_1_block_diagram.m
% Author : PARK, SEHO
% Task   : Homework 2 - Problem 1 (1)
%
% Objective
%   Draw the transmit / receive chain used in Homework 2 (my own
%   re-implementation in ofdm_offset_lab.m) and show where the FFT window
%   is placed for a negative and a positive timing offset.
%
% Chain
%   QPSK -> IFFT (x sqrt N) -> add CP -> channel (ideal or 6-tap) ->
%   FFT window with timing offset tau -> remove CP -> FFT (/ sqrt N) ->
%   [phase compensation exp(-j 2 pi k tau / N)] -> [divide by H_k] -> detect

clear; close all; clc;

%% 0. Path setup
thisDir = fileparts(mfilename('fullpath'));
if isempty(thisDir), thisDir = pwd; end
addpath(thisDir);

%% 1. Block diagram
figure('Name', 'HW2 block diagram', 'Position', [40 80 1400 640]);
subplot(2, 1, 1); axis([0 100 0 30]); axis off; hold on;
tx = {'Bits', 'QPSK mapper', 'S/P', 'IFFT (N = 128)', 'Add CP (N_{cp} = 32)', 'P/S'};
rx = {'S/P + timing \tau', 'Remove CP', 'FFT (N = 128)', 'Phase comp.', 'Channel eq. (\div H_k)', 'Detect'};
w = 13;  gap = 3.5;
for i = 1:numel(tx)
    x0 = 2 + (i-1)*(w + gap) * 0.98;
    rectangle('Position', [x0 19 w 8], 'Curvature', 0.15, 'EdgeColor', [0.3 0.75 1], 'LineWidth', 1.4);
    text(x0 + w/2, 23, tx{i}, 'HorizontalAlignment', 'center', 'Color', 'w', 'FontSize', 10);
    if i < numel(tx), annotation_arrow(x0 + w, x0 + w + gap*0.98, 23); end
    x1 = 2 + (numel(rx) - i)*(w + gap) * 0.98;
    style = '-';  if any(i == [4 5]), style = '--'; end
    rectangle('Position', [x1 3 w 8], 'Curvature', 0.15, 'EdgeColor', [1 0.6 0.2], 'LineWidth', 1.4, 'LineStyle', style);
    text(x1 + w/2, 7, rx{i}, 'HorizontalAlignment', 'center', 'Color', 'w', 'FontSize', 10);
    if i < numel(rx), annotation_arrow(x1, x1 - gap*0.98, 7); end
end
xe = 2 + 5*(w + gap)*0.98 + w;
plot([xe xe+1.5 xe+1.5 xe], [23 23 7 7], 'w-', 'LineWidth', 1.2);
text(xe + 2, 15, {'Channel', 'ideal (P1)', '6-tap ISI (P2)'}, 'Color', [0.85 0.85 0.85], 'FontSize', 9);
text(50, 14.5, 'dashed blocks: only when compensation is ON', 'HorizontalAlignment', 'center', ...
     'Color', [0.7 0.7 0.7], 'FontSize', 9);
title('Homework 2 transceiver (own implementation)');

%% 2. Where the FFT window falls (CP on)
r = ofdm_offset_lab(struct('Ncp', 32, 'offset', 0));
N = 128;  Ncp = 32;
subplot(2, 1, 2);
n = 1:numel(r.tx);
blk = mod(n - 1, N + Ncp) < Ncp;                       % true inside a CP
stem(n(~blk), abs(r.tx(~blk)), '.', 'Color', [0.3 0.75 1]); hold on;
stem(n(blk),  abs(r.tx(blk)),  '.', 'Color', [1 0.4 0.3]);
s2 = (N + Ncp) + Ncp + 1;                              % nominal start of block 2
cols = {[0.6 1 0.4], [1 1 1], [1 0.85 0.2]};
offs = [-16 0 12];
for i = 1:3
    a = s2 + offs(i);
    plot([a a+N-1], [3.2 + 0.35*i, 3.2 + 0.35*i], '-', 'Color', cols{i}, 'LineWidth', 4);
end
hold off; grid on; xlim([N+Ncp-20, 3*(N+Ncp)+20]); ylim([0 4.5]);
xlabel('Sample index'); ylabel('|x[n]|');
legend('IFFT samples', 'CP samples', 'window \tau = -16 (inside CP: cyclic shift)', ...
       'window \tau = 0', 'window \tau = +12 (takes next block: ISI)', 'Location', 'northeastoutside');
title('FFT window of block 2 for different timing offsets');

%% 3. Save
exportgraphics(gcf, fullfile(thisDir, 'fig_P1_1_block_diagram.png'), 'Resolution', 150);

function annotation_arrow(xa, xb, y)
% Draw a small arrow inside the current axes from (xa, y) to (xb, y).
    plot([xa xb], [y y], 'w-', 'LineWidth', 1.2);
    d = sign(xb - xa) * 0.8;
    plot([xb - d, xb, xb - d], [y + 0.8, y, y - 0.8], 'w-', 'LineWidth', 1.2);
end
