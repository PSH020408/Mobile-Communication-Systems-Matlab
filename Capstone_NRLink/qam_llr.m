function L = qam_llr(z, M, nv)
%QAM_LLR  Max-log bit LLRs for the square QAM of qam_mapper (Part 1).
%
%   L = qam_llr(z, M, nv)
%
%   z  : equalized symbols (unit-gain), vector
%   nv : noise (+ interference) variance of each z, scalar or same size
%   L  : column of LLRs, log2(M) per symbol in the order of qam_mapper.
%        L > 0 means bit 0 is more likely (convention of vitdec 'unquant').
%
%   Max-log approximation:
%     L_b = ( min_{c: b=1} |z - c|^2 - min_{c: b=0} |z - c|^2 ) / nv
%
%   Author : PARK, SEHO

    persistent cache
    k = log2(M);
    if isempty(cache) || cache.M ~= M
        lab = dec2bin(0:M-1, k) - '0';                    % M-by-k labels
        cache.M = M;  cache.lab = logical(lab);
        cache.c = qam_mapper(reshape(lab.', [], 1), M);    % M-by-1 points
    end
    z  = z(:);  nv = nv(:);
    D  = abs(z - cache.c.').^2;                            % numel(z)-by-M
    L  = zeros(k, numel(z));
    for b = 1:k
        d1 = min(D(:, cache.lab(:, b)), [], 2);
        d0 = min(D(:, ~cache.lab(:, b)), [], 2);
        L(b, :) = ((d1 - d0) ./ nv).';
    end
    L = L(:);
end
