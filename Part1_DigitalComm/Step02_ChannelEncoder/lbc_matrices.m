function [G, H] = lbc_matrices(P)
%LBC_MATRICES  Generator and parity-check matrices of a systematic (n,k)
%              linear block code.
%
%   [G, H] = lbc_matrices(P)
%
%   Input
%     P : k-by-(n-k) parity sub-matrix (binary)
%
%   Output
%     G : k-by-n generator matrix     G = [ P | I_k ]
%     H : (n-k)-by-n parity-check matrix   H = [ I_(n-k) | P^T ]
%
%   Codeword structure (lecture note, p.11)
%     U = [ p_1 ... p_(n-k) | m_1 ... m_k ]
%           n-k parity bits    k message bits
%
%   Property
%     G * H^T = P + P = 0  (mod 2)
%
%   Author : PARK, SEHO

    [k, nk] = size(P);          % size() returns [rows, columns]

    G = [P, eye(k)];            % eye(k) = k-by-k identity matrix
    H = [eye(nk), P.'];         % P.' = transpose of P
end
