function [mf, idx] = fold_metric(m, P, numSym)
%FOLD_METRIC  Add a timing metric over consecutive OFDM symbols.
%
%   [mf, idx] = fold_metric(m, P, numSym)
%
%   The CP repeats every P = N + Ncp samples, so the metric of symbols
%   0 .. numSym-1 can be added at the same phase phi = 1..P:
%       mf(phi) = sum_s m(phi + s P)
%   Averaging over symbols reduces the noise of the estimate.
%   idx : the phases 1..P (for plotting).
%
%   Author : PARK, SEHO

    idx = (1:P).';
    mf  = zeros(P, 1);
    for s = 0:numSym-1
        t = idx + s*P;
        ok = t <= numel(m);
        mf(ok) = mf(ok) + m(t(ok));
    end
end
