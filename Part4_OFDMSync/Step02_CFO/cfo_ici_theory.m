function [Pdes, Pici, cpe] = cfo_ici_theory(epsilon, N)
%CFO_ICI_THEORY  Wanted-signal and ICI power caused by a fractional CFO.
%
%   [Pdes, Pici, cpe] = cfo_ici_theory(epsilon, N)
%
%   Lecture note 4, p.22:
%     Y[k] = e^{j pi eps (N-1)/N} * sin(pi eps) / (N sin(pi eps / N)) * H[k] X[k]
%            + I[k] + Z[k]
%   With unit-power i.i.d. symbols the total power on a subcarrier stays 1,
%   so the ICI power is whatever the wanted term loses:
%     Pdes = | sin(pi eps) / (N sin(pi eps / N)) |^2,   Pici = 1 - Pdes
%   cpe : common phase error pi eps (N-1)/N  [rad], the same on every subcarrier
%
%   Author : PARK, SEHO

    g    = sin(pi*epsilon) ./ (N * sin(pi*epsilon/N));
    g(epsilon == 0) = 1;
    Pdes = abs(g).^2;
    Pici = 1 - Pdes;
    cpe  = pi * epsilon * (N - 1) / N;
end
