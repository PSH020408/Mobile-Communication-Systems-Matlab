function z = zc_sequence(u, Nzc)
%ZC_SEQUENCE  Zadoff-Chu sequence (used as the primary synchronization signal).
%
%   z = zc_sequence(u, Nzc)
%
%   Input
%     u   : root index (LTE PSS uses 25, 29, 34 for the three cell IDs)
%     Nzc : odd sequence length
%
%   Output
%     z   : Nzc-by-1 sequence  z(n) = exp(-j pi u n (n+1) / Nzc),  n = 0..Nzc-1
%
%   Properties (lecture p.33): constant amplitude, ideal periodic
%   autocorrelation, low cross-correlation between different roots ->
%   the receiver finds both WHERE the signal is and WHICH root (cell ID).
%
%   Author : PARK, SEHO

    n = (0:Nzc-1).';
    z = exp(-1j*pi*u*n.*(n+1)/Nzc);
end
