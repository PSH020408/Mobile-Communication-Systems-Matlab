function d = mseq_pss(nid2)
%MSEQ_PSS  5G NR primary synchronization signal (BPSK m-sequence, length 127).
%
%   d = mseq_pss(nid2)
%
%   Input
%     nid2 : cell ID part N_ID^(2) = 0, 1 or 2
%
%   Output
%     d    : 127-by-1 sequence of +-1
%
%   3GPP TS 38.211, Sec. 7.4.2.2.1:
%     x(i+7) = (x(i+4) + x(i)) mod 2,  [x(6) ... x(0)] = [1 1 1 0 1 1 0]
%     d(n)   = 1 - 2 x(m),  m = (n + 43 nid2) mod 127,  n = 0..126
%   The three cell IDs are cyclic shifts of one m-sequence. Unlike a
%   Zadoff-Chu sequence, a shift of an m-sequence in frequency does NOT look
%   like a timing phase ramp, so integer CFO and timing are not ambiguous.
%
%   Author : PARK, SEHO

    x = zeros(127 + 7, 1);
    x(1:7) = [0 1 1 0 1 1 1];                  % x(0) ... x(6)
    for i = 1:127
        x(i + 7) = mod(x(i + 4) + x(i), 2);
    end
    n = (0:126).';
    m = mod(n + 43*nid2, 127);
    d = 1 - 2*x(m + 1);
end
