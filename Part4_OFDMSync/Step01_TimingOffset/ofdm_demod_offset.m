function Y = ofdm_demod_offset(y, N, Ncp, S, delta)
%OFDM_DEMOD_OFFSET  OFDM demodulation with a shifted FFT window.
%
%   Y = ofdm_demod_offset(y, N, Ncp, S, delta)
%
%   Input
%     y     : received serial signal, symbol 1 starts (with its CP) at y(1)
%     N     : FFT size,  Ncp : CP length,  S : number of OFDM symbols
%     delta : timing offset of the FFT window in samples
%             delta = 0      : ideal start (right after the CP)   - case A
%             -Ncp <= delta < 0 : window starts inside the CP      - case B
%             delta > 0 or delta < -Ncp : window crosses into the
%                              next / previous symbol              - case C
%
%   Output
%     Y     : N-by-S demodulated subcarriers (unitary FFT)
%
%   Samples outside the received signal are taken as zero.
%
%   Author : PARK, SEHO

    P    = N + Ncp;
    ypad = [zeros(P, 1); y(:); zeros(2*P, 1)];
    Y    = zeros(N, S);
    for s = 1:S
        start   = P + (s-1)*P + Ncp + delta + 1;
        Y(:, s) = fft(ypad(start : start + N - 1)) / sqrt(N);
    end
end
