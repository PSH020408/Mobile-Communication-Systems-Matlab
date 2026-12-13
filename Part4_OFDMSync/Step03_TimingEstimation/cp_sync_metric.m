function [Lambda, gamma, D] = cp_sync_metric(r, N, Ncp, snrLin)
%CP_SYNC_METRIC  Cyclic-prefix based timing / frequency metrics.
%
%   [Lambda, gamma, D] = cp_sync_metric(r, N, Ncp, snrLin)
%
%   Input
%     r      : received samples (column)
%     N, Ncp : FFT size and CP length
%     snrLin : SNR per sample (linear), used by the ML weighting rho
%
%   Output (one value per candidate CP start theta = 1, 2, ...)
%     gamma(theta)  = sum_{k=theta}^{theta+Ncp-1} r(k) r*(k+N)
%     Lambda(theta) = |gamma(theta)| - rho * Phi(theta)          (van de Beek ML)
%                     Phi = 1/2 sum ( |r(k)|^2 + |r(k+N)|^2 ),  rho = SNR/(SNR+1)
%     D(theta)      = sum |r(k) - r(k+N)|^2                      (lecture p.26,
%                     minimum-difference metric: the CP equals the symbol tail)
%
%   Timing:   theta_hat = argmax Lambda   (or argmin D)
%   Fract. CFO (van de Beek, lecture p.28):  eps_hat = -angle(gamma(theta_hat)) / (2 pi)
%
%   Sliding sums are computed with cumulative sums (O(length) work).
%
%   Author : PARK, SEHO

    r   = r(:);
    K   = numel(r) - N;                          % products r(k) r*(k+N)
    p   = r(1:K) .* conj(r(1+N:N+K));
    e   = 0.5 * (abs(r(1:K)).^2 + abs(r(1+N:N+K)).^2);
    d   = abs(r(1:K) - r(1+N:N+K)).^2;
    win = @(v) cumwin(v, Ncp);

    gamma  = win(p);
    Phi    = win(e);
    D      = win(d);
    rho    = snrLin / (snrLin + 1);
    Lambda = abs(gamma) - rho * Phi;
end

function s = cumwin(v, L)
% Sum of v over every window of length L: s(t) = sum(v(t:t+L-1)).
    c = [0; cumsum(v)];
    s = c(1+L:end) - c(1:end-L);
end
