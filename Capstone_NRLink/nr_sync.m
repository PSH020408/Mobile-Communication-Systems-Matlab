function [nHat, idHat, cfoHat, metric] = nr_sync(y, cfg, searchLen)
%NR_SYNC  PSS timing / cell-ID detection and CP-based fractional CFO estimate.
%
%   [nHat, idHat, cfoHat, metric] = nr_sync(y, cfg, searchLen)
%
%   y         : NR-by-L received samples (start of the slot is unknown)
%   searchLen : number of candidate start positions
%
%   nHat   : estimated first sample of the FFT window of symbol 1 (PSS)
%   idHat  : detected PSS index N_ID^(2) (0, 1, 2)
%   cfoHat : estimated CFO [Hz]
%   metric : searchLen-by-3 correlation metric (for plotting)
%
%   1) Timing + cell ID (Part 4, Step 6, here with the NR m-sequence):
%        metric(n, c) = sum_r | sum_i y_r(n + i) p_c*(i) |^2
%      p_c = time-domain PSS of candidate c (127 subcarriers, no CP).
%   2) Fractional CFO (van de Beek, Part 4, Step 4) over all 14 symbols:
%        gamma = sum y(n) y*(n + N) over the CP (first 8 CP samples skipped:
%        they carry ISI from the previous symbol), eps = -angle(gamma)/(2 pi)
%      CFO = eps * SCS (|CFO| < SCS/2 assumed: no integer part).
%
%   Author : PARK, SEHO

    NR = size(y, 1);  N = cfg.N;
    metric = zeros(searchLen, 3);
    for c = 0:2
        F = zeros(N, 1);
        F(cfg.bins(cfg.pssSc)) = mseq_pss(c);
        p = ifft(F) * sqrt(N);
        for r = 1:NR
            v = conv(y(r, 1:searchLen + N - 1), conj(flipud(p)).');
            metric(:, c + 1) = metric(:, c + 1) + abs(v(N:N + searchLen - 1)).'.^2;
        end
    end
    [mx, idx] = max(metric(:));
    [nHat, cIdx] = ind2sub(size(metric), idx);
    idHat = cIdx - 1;
    metric = metric / mx;

    skip = 8;  gam = 0;
    for m = 1:cfg.nSym
        s0 = nHat + (m-1)*cfg.Ls;                       % FFT start of symbol m
        cp = (s0 - cfg.Ncp + skip):(s0 - 1);
        cp = cp(cp >= 1 & cp + N <= size(y, 2));
        gam = gam + sum(y(:, cp) .* conj(y(:, cp + N)), 'all');
    end
    cfoHat = -angle(gam) / (2*pi) * cfg.scs;
end
