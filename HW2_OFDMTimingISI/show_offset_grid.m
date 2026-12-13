function show_offset_grid(R, offsets, rowNames, ttl)
%SHOW_OFFSET_GRID  Received constellations for several timing offsets.
%
%   show_offset_grid(R, offsets, rowNames, ttl)
%     R        : cell array {row, col} of ofdm_offset_lab results
%     offsets  : offsets (one per column), used for the panel titles
%     rowNames : label of each row (e.g. 'CP off', 'CP on')
%     ttl      : figure title
%
%   Each panel overlays all analysed blocks (QPSK reference points as +)
%   and prints the SIR after the processing that was applied.
%
%   Author : PARK, SEHO

    [nr, nc] = size(R);
    t = tiledlayout(nr, nc, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(t, ttl);
    for r = 1:nr
        for c = 1:nc
            nexttile;
            Y = R{r, c}.Y;
            plot(real(Y(:)), imag(Y(:)), '.', 'MarkerSize', 6); hold on;
            q = [1+1j, 1-1j, -1+1j, -1-1j]/sqrt(2);
            plot(real(q), imag(q), 'w+', 'MarkerSize', 9, 'LineWidth', 1.3); hold off;
            axis equal; grid on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
            set(gca, 'XTick', [-1 0 1], 'YTick', [-1 0 1]);
            if R{r, c}.sirDb >= 100,     st = 'exact';
            elseif R{r, c}.sirDb <= -30, st = 'SIR < -30 dB';
            else,                        st = sprintf('SIR %.1f dB', R{r, c}.sirDb);
            end
            title(sprintf('%s, \\tau = %+d\n%s', rowNames{r}, offsets(c), st), ...
                  'FontSize', 9, 'FontWeight', 'normal');
        end
    end
end
