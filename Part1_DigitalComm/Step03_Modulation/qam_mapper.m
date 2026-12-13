function symbols = qam_mapper(bits, M)
%QAM_MAPPER  Gray-mapped square M-QAM modulation (3GPP NR style).
%
%   symbols = qam_mapper(bits, M)
%
%   Input
%     bits    : L-by-1 column vector of bits (L must be a multiple of log2(M))
%     M       : modulation order, 4, 16, 64, 256, ... (square QAM)
%
%   Output
%     symbols : (L/log2(M))-by-1 complex symbols, average power = 1
%
%   Mapping rule (lecture note p.24-25, 3GPP TS 38.211 Sec. 5.1)
%     - R = log2(M) bits per symbol: b(0) b(1) ... b(R-1)
%     - R/2 bits go to I (b0, b2, b4, ...), R/2 bits go to Q (b1, b3, b5, ...)
%     - Each dimension is a uniform, Gray-coded PAM. With s_i = 1 - 2*b_i:
%         4QAM  : I = s0
%         16QAM : I = s0 * (2 - s2)
%         64QAM : I = s0 * (4 - s2 * (2 - s4))
%       (Q is the same with the odd bits)
%     - Normalization by sqrt(2(M-1)/3) -> 1/sqrt(2), 1/sqrt(10), 1/sqrt(42)
%
%   Author : PARK, SEHO

    R = log2(M);                              % bits per symbol
    m = R / 2;                                % bits per dimension
    if mod(R, 2) ~= 0 || m < 1
        error('M must be a square QAM order (4, 16, 64, ...).');
    end
    if mod(numel(bits), R) ~= 0
        error('Number of bits (%d) must be a multiple of log2(M) = %d.', numel(bits), R);
    end

    B = reshape(bits, R, []).';               % one symbol (R bits) per row
    S = 1 - 2*B;                              % bit 0 -> +1, bit 1 -> -1

    SI = S(:, 1:2:end);                       % b0, b2, b4, ... -> I
    SQ = S(:, 2:2:end);                       % b1, b3, b5, ... -> Q

    I = pam_level(SI, m);
    Q = pam_level(SQ, m);

    symbols = (I + 1j*Q) / sqrt(2*(M - 1)/3); % unit average power
end

function v = pam_level(S, m)
% Build the Gray-coded PAM level from the inside out:
%   v = s_m,  then  v = s_i * (2^(m-i) - v)  for i = m-1, ..., 1
    v = S(:, m);
    for i = m-1:-1:1
        v = S(:, i) .* (2^(m-i) - v);         % .* = element-wise product
    end
end
