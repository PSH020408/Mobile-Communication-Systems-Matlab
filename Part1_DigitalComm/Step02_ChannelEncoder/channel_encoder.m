function codedBits = channel_encoder(bits, G)
%CHANNEL_ENCODER  Encode a bit stream with an (n,k) linear block code.
%
%   codedBits = channel_encoder(bits, G)
%
%   Input
%     bits      : L-by-1 column vector of information bits
%                 (L must be a multiple of k)
%     G         : k-by-n generator matrix
%
%   Output
%     codedBits : (L*n/k)-by-1 column vector of coded bits
%
%   Operation
%     1) Split the bit stream into blocks of k bits (one message m per row)
%     2) Each block is mapped to a codeword  U = m * G  (mod 2)
%     3) Concatenate the codewords back into one bit stream
%
%   Author : PARK, SEHO

    [k, n] = size(G);
    L = numel(bits);            % numel = number of elements

    if mod(L, k) ~= 0           % ~= means "not equal"
        error('Number of bits (%d) must be a multiple of k (%d).', L, k);
    end

    % reshape fills column by column, so reshape to k rows then transpose:
    % each ROW of msg becomes one k-bit message block
    msg = reshape(bits, k, []).';           % (L/k)-by-k

    % matrix product over GF(2): ordinary product, then modulo 2
    U = mod(msg * G, 2);                    % (L/k)-by-n, one codeword per row

    % back to one column stream (row by row)
    codedBits = reshape(U.', [], 1);
end
