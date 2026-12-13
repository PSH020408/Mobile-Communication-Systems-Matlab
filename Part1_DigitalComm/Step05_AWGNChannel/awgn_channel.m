function [y, N0] = awgn_channel(x, EsN0_dB)
%AWGN_CHANNEL  Add complex white Gaussian noise for a given Es/N0.
%
%   [y, N0] = awgn_channel(x, EsN0_dB)
%
%   Input
%     x       : transmitted samples (symbols, or a pulse-shaped waveform)
%     EsN0_dB : symbol energy over noise PSD [dB]
%
%   Output
%     y       : received samples  y = x + n
%     N0      : noise variance per complex sample (E|n|^2 = N0)
%
%   Assumptions (true for every step of this project)
%     - Symbols have unit average energy: Es = E|s|^2 = 1
%     - The pulse-shaping filter has unit energy: sum(h.^2) = 1
%
%   Why the noise variance does not depend on samples per symbol
%     n ~ CN(0, N0): real and imaginary parts are independent N(0, N0/2).
%     After the unit-energy matched filter (Step 6), the symbol sample has
%     signal energy Es = 1 and noise variance N0 * sum(h.^2) = N0,
%     so the detector sees exactly Es/N0. With sps = 1 (no pulse shaping)
%     the same holds directly.
%
%   Author : PARK, SEHO

    N0 = 10^(-EsN0_dB/10);                     % Es = 1  ->  N0 = 1/(Es/N0)
    n  = sqrt(N0/2) * (randn(size(x)) + 1j*randn(size(x)));
    y  = x + n;
end
