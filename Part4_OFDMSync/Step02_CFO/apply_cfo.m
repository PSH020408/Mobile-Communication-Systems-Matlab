function r = apply_cfo(x, epsilon, N, n0)
%APPLY_CFO  Apply a carrier frequency offset to a baseband signal.
%
%   r = apply_cfo(x, epsilon, N)
%   r = apply_cfo(x, epsilon, N, n0)
%
%   Input
%     x       : baseband samples (column)
%     epsilon : CFO normalized by the subcarrier spacing, f_off / Delta_f
%               (integer part = whole subcarriers, fractional part < 0.5)
%     N       : FFT size (one subcarrier spacing = 1/N cycles per sample)
%     n0      : (optional) index of the first sample, default 0
%
%   Output
%     r       : r[n] = x[n] e^{j 2 pi epsilon n / N}
%
%   Author : PARK, SEHO

    if nargin < 4, n0 = 0; end
    n = (n0 : n0 + numel(x) - 1).';
    r = x(:) .* exp(1j*2*pi*epsilon*n/N);
end
