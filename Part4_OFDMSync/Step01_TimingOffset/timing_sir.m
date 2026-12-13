function [sirDb, a] = timing_sir(Y, R)
%TIMING_SIR  Signal-to-distortion ratio of demodulated OFDM symbols.
%
%   [sirDb, a] = timing_sir(Y, R)
%
%   Input
%     Y : received subcarriers (any size)
%     R : ideal reference (same size), e.g. H .* X .* e^{j2pi k delta/N}
%
%   Output
%     a     : least-squares gain of the wanted part,  a = <Y, R> / <R, R>
%     sirDb : 10 log10( |a|^2 ||R||^2 / ||Y - a R||^2 )
%
%   With a timing error the wanted part is attenuated (a < 1) and the rest
%   becomes ICI + ISI. Projecting onto R separates the two.
%
%   Author : PARK, SEHO

    a     = sum(Y .* conj(R), 'all') / sum(abs(R).^2, 'all');
    num   = abs(a)^2 * sum(abs(R).^2, 'all');
    den   = sum(abs(Y - a*R).^2, 'all');
    sirDb = 10*log10(num / max(den, realmin));
end
