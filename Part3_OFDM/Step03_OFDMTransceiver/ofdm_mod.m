function x = ofdm_mod(X, Ncp)
%OFDM_MOD  OFDM modulator: IFFT per symbol and cyclic-prefix insertion.
%
%   x = ofdm_mod(X)
%   x = ofdm_mod(X, Ncp)
%
%   Input
%     X   : N-by-S matrix, column s = the N subcarrier symbols of OFDM symbol s
%     Ncp : (optional) cyclic prefix length in samples, default 0
%
%   Output
%     x   : (N+Ncp)*S-by-1 serial time-domain signal
%
%   Operation (lecture p.20-25, 34)
%     x_s[n] = sqrt(N) * IFFT{X_s}[n] = (1/sqrt(N)) sum_k X_s[k] e^{j2pi kn/N}
%     The sqrt(N) scaling makes the IFFT unitary: E|x[n]|^2 = E|X[k]|^2,
%     so the time-domain power equals the per-subcarrier symbol power.
%     CP: copy the last Ncp samples of each symbol to its front.
%
%   Author : PARK, SEHO

    if nargin < 2, Ncp = 0; end
    N  = size(X, 1);
    xt = ifft(X, N, 1) * sqrt(N);              % IFFT down each column
    xt = [xt(end-Ncp+1:end, :); xt];           % prepend the cyclic prefix
    x  = xt(:);                                % parallel -> serial
end
