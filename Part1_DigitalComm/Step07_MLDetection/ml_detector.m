function [bitsHat, sHat, idx] = ml_detector(r, M, metric)
%ML_DETECTOR  Maximum-likelihood symbol detection for M-QAM over AWGN.
%
%   [bitsHat, sHat, idx] = ml_detector(r, M)
%   [bitsHat, sHat, idx] = ml_detector(r, M, metric)
%
%   Input
%     r       : N-by-1 received symbol samples (matched-filter output)
%     M       : modulation order (same mapping as qam_mapper.m)
%     metric  : 'distance' (default) or 'correlation'
%
%   Output
%     bitsHat : (N*log2(M))-by-1 detected bits
%     sHat    : N-by-1 detected constellation points
%     idx     : N-by-1 index (1..M) of the detected point
%
%   Rule (lecture note p.27-29)
%     With equiprobable symbols and AWGN, MAP = ML = minimum Euclidean
%     distance:
%         s_hat = argmin_m |r - s_m|^2
%     Expanding |r - s_m|^2 = |r|^2 - 2 Re{r s_m*} + |s_m|^2 and dropping
%     |r|^2 (same for every m) gives the equivalent correlation metric:
%         s_hat = argmax_m  Re{r s_m*} - |s_m|^2 / 2
%
%   Implementation
%     All N-by-M metrics are computed at once (no loop over symbols):
%     r is N-by-1 and c.' is 1-by-M, so r - c.' expands to N-by-M.
%
%   Author : PARK, SEHO

    if nargin < 3
        metric = 'distance';
    end

    R        = log2(M);
    bitTable = dec2bin(0:M-1, R) - '0';                  % M-by-R labels
    c        = qam_mapper(reshape(bitTable.', [], 1), M); % M-by-1 points

    r = r(:);
    switch metric
        case 'distance'
            D = abs(r - c.').^2;                         % N-by-M distances
            [~, idx] = min(D, [], 2);                    % min along each row
        case 'correlation'
            C = real(r .* conj(c.')) - abs(c.').^2 / 2;  % N-by-M metrics
            [~, idx] = max(C, [], 2);
        otherwise
            error('metric must be ''distance'' or ''correlation''.');
    end

    sHat    = c(idx);
    bitsHat = reshape(bitTable(idx, :).', [], 1);        % symbol -> bits
end
