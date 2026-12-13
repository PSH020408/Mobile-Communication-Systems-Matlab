function [leaders, syndromes] = syndrome_table(H)
%SYNDROME_TABLE  Coset-leader (syndrome look-up) table of a linear block code.
%
%   [leaders, syndromes] = syndrome_table(H)
%
%   Input
%     H         : (n-k)-by-n parity-check matrix
%
%   Output
%     leaders   : 2^(n-k)-by-n error patterns; row i is the most likely
%                 error pattern for the syndrome whose integer value is i-1
%     syndromes : 2^(n-k)-by-(n-k) the syndromes (binary), same row order
%
%   Rule
%     For each syndrome S = e H^T, keep the error pattern e of MINIMUM
%     weight (fewest bit errors = most likely on a channel with p < 1/2).
%     Patterns are searched in increasing weight: 0, 1, 2, ...
%     When several patterns of the same weight share one syndrome, the
%     first one found is kept (any of them is equally likely).
%
%   Author : PARK, SEHO

    [nk, n]  = size(H);
    numSyn   = 2^nk;
    leaders  = zeros(numSyn, n);
    filled   = false(numSyn, 1);
    weights  = 2.^(nk-1:-1:0).';               % binary -> integer weights

    filled(1) = true;                          % syndrome 0 -> no error
    for w = 1:n
        pos = nchoosek(1:n, w);                % all ways to place w errors
        for i = 1:size(pos, 1)
            e = zeros(1, n);
            e(pos(i, :)) = 1;
            sIdx = mod(e * H.', 2) * weights + 1;
            if ~filled(sIdx)
                leaders(sIdx, :) = e;
                filled(sIdx) = true;
            end
        end
        if all(filled), break; end
    end

    syndromes = dec2bin(0:numSyn-1, nk) - '0';
end
