function [bitsHat, numCorrected] = channel_decoder(codedBitsHat, G, H)
%CHANNEL_DECODER  Syndrome decoding of a systematic (n,k) linear block code.
%
%   [bitsHat, numCorrected] = channel_decoder(codedBitsHat, G, H)
%
%   Input
%     codedBitsHat : detected coded bits (hard decisions from Step 7)
%     G, H         : generator / parity-check matrices (lbc_matrices.m)
%
%   Output
%     bitsHat      : decoded information bits
%     numCorrected : number of codewords in which a correction was made
%
%   Operation (lecture note p.18)
%     1) Split into n-bit received words r
%     2) Syndrome          S = r H^T            (mod 2)
%     3) Look up the error pattern  e_hat = leader(S)
%     4) Corrected word    U_hat = r + e_hat    (mod 2)
%     5) Systematic code: message = last k bits of U_hat
%
%   Author : PARK, SEHO

    [k, n] = size(G);
    nk     = n - k;

    Rw = reshape(codedBitsHat, n, []).';            % one received word per row
    S  = mod(Rw * H.', 2);                          % syndromes, one per row

    leaders = syndrome_table(H);
    sIdx    = S * (2.^(nk-1:-1:0)).' + 1;           % syndrome -> row index
    Ehat    = leaders(sIdx, :);

    Uhat    = mod(Rw + Ehat, 2);
    bitsHat = reshape(Uhat(:, nk+1:end).', [], 1);  % message part [m1..mk]

    numCorrected = sum(any(Ehat, 2));
end
