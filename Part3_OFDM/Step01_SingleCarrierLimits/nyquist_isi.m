function evmPct = nyquist_isi(alpha, ratio, span)
%NYQUIST_ISI  Residual ISI when a raised-cosine pulse designed for period T
%             is used to send symbols every T' = ratio * T.
%
%   evmPct = nyquist_isi(alpha, ratio)
%   evmPct = nyquist_isi(alpha, ratio, span)
%
%   Input
%     alpha : roll-off of the raised-cosine (Nyquist) pulse p(t), 0..1
%     ratio : T' / T  (< 1 means "transmitting faster", lecture p.4)
%     span  : (optional) number of neighbouring symbols counted, default 50
%
%   Output
%     evmPct : RMS ISI relative to the wanted symbol [%], i.i.d. unit-power data
%              EVM = sqrt( sum_{m ~= 0} p(m T')^2 ) / p(0)
%
%   Lecture p.5:  y(t_n) = a_n p(0) + sum_{n' ~= n} a_n' p((n - n')T)
%   No ISI requires p(nT) = 0 for n ~= 0 (Nyquist criterion). Sampling the
%   same pulse at multiples of T' ~= T breaks this condition.
%
%   Author : PARK, SEHO

    if nargin < 3, span = 50; end
    m  = [-span:-1, 1:span];
    t  = m * ratio;                          % neighbours' offsets in units of T
    p  = rc_pulse_value(t, alpha);
    evmPct = 100 * sqrt(sum(p.^2)) / rc_pulse_value(0, alpha);
end

function p = rc_pulse_value(t, a)
% Raised-cosine pulse p(t) with p(0) = 1 (t in units of T).
    p = sinc(t) .* cos(pi*a*t) ./ (1 - (2*a*t).^2);
    sing = abs(abs(2*a*t) - 1) < 1e-10;      % t = +-1/(2a): limit value
    p(sing) = pi/4 * sinc(1/(2*a));
end
