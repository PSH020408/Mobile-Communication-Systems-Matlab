function [nHat, idHat, C] = pss_detect(r, pssTime)
%PSS_DETECT  Timing and cell ID by cross-correlation with the PSS candidates.
%
%   [nHat, idHat, C] = pss_detect(r, pssTime)
%
%   Input
%     r       : received samples (column)
%     pssTime : N-by-3 time-domain PSS of the three candidates (cell ID 0, 1, 2)
%
%   Output
%     nHat  : sample index where the PSS (without its CP) starts
%     idHat : detected cell ID 0, 1 or 2
%     C     : correlation magnitude, C(n, c) = |sum_m r(n+m) p_c*(m)| / N
%
%   Lecture p.33-34: the receiver knows the candidate sequences, slides each
%   one over the received signal and picks the (time, sequence) pair with
%   the largest correlation -> symbol timing and cell ID at once.
%
%   Author : PARK, SEHO

    N = size(pssTime, 1);
    L = numel(r) - N + 1;
    C = zeros(L, 3);
    for c = 1:3
        full = conv(r, flipud(conj(pssTime(:, c))));   % sliding correlation
        C(:, c) = abs(full(N : N + L - 1)) / N;
    end
    [~, k] = max(C(:));
    [nHat, col] = ind2sub(size(C), k);
    idHat = col - 1;
end
