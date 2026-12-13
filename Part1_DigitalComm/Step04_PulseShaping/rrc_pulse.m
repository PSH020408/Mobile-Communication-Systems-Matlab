function h = rrc_pulse(alpha, span, sps)
%RRC_PULSE  Root-raised cosine (RRC) pulse, unit energy.
%
%   h = rrc_pulse(alpha, span, sps)
%
%   Input
%     alpha : roll-off factor, 0 <= alpha <= 1
%     span  : filter length in symbols (pulse is truncated to +-span/2 symbols)
%     sps   : samples per symbol (oversampling factor)
%
%   Output
%     h     : (span*sps + 1)-by-1 impulse response, sum(h.^2) = 1
%
%   Formula (t in units of the symbol period T)
%            sin(pi t (1-a)) + 4 a t cos(pi t (1+a))
%     h(t) = ---------------------------------------
%                  pi t (1 - (4 a t)^2)
%   Special points
%     t = 0          : 1 - a + 4a/pi
%     t = +-1/(4a)   : a/sqrt(2) [ (1+2/pi) sin(pi/(4a)) + (1-2/pi) cos(pi/(4a)) ]
%
%   Author : PARK, SEHO

    t = (-span*sps/2 : span*sps/2).' / sps;    % time axis in symbols (column)
    a = alpha;
    h = zeros(size(t));

    % logical masks select which samples use which expression
    isZero = abs(t) < 1e-12;
    isSing = (a > 0) & (abs(abs(4*a*t) - 1) < 1e-9);
    isGen  = ~isZero & ~isSing;

    h(isZero) = 1 - a + 4*a/pi;
    h(isSing) = a/sqrt(2) * ((1 + 2/pi)*sin(pi/(4*a)) + (1 - 2/pi)*cos(pi/(4*a)));

    tg = t(isGen);
    h(isGen) = (sin(pi*tg*(1 - a)) + 4*a*tg.*cos(pi*tg*(1 + a))) ...
               ./ (pi*tg.*(1 - (4*a*tg).^2));

    h = h / sqrt(sum(h.^2));                    % unit energy
end
