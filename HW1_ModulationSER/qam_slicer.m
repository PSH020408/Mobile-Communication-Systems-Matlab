function [idx, sHat] = qam_slicer(r, M)
%QAM_SLICER  Minimum-distance detector for square M-QAM (fast version).
%
%   [idx, sHat] = qam_slicer(r, M)
%
%   Input
%     r    : received (already equalized) samples, any shape
%     M    : 4, 16, 64, ...  (same constellation as qam_mapper, unit power)
%
%   Output
%     idx  : integer label of the decided point (I level index * sqrtM + Q index)
%     sHat : decided constellation point (same shape as r)
%
%   Why a slicer?
%     The decision regions of square QAM are rectangles, so the minimum-
%     distance (ML in AWGN) decision is obtained by rounding I and Q
%     separately to the nearest PAM level. This gives exactly the same
%     decision as comparing |r - c|^2 with all M points (ml_detector of
%     Part 1), but needs no M-column distance matrix, so millions of
%     symbols can be tested quickly. Only symbol decisions are needed for
%     SER, so the bit labels are not reconstructed here.
%
%   Author : PARK, SEHO

    L     = sqrt(M);                           % levels per dimension
    scale = sqrt(2*(M - 1)/3);                 % qam_mapper normalization
    x = real(r) * scale;                       % back to levels -L+1, ..., L-1
    y = imag(r) * scale;
    kI = min(max(round((x + L - 1)/2), 0), L - 1);   % nearest level index 0..L-1
    kQ = min(max(round((y + L - 1)/2), 0), L - 1);
    idx  = kI * L + kQ;
    sHat = ((2*kI - L + 1) + 1j*(2*kQ - L + 1)) / scale;
end
