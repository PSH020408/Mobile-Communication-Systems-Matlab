function [sirDb, Y, X, H] = ofdm_sir(hc, N, Ncp, S, M)
%OFDM_SIR  Signal-to-(ISI+ICI) ratio of noiseless OFDM over a channel.
%
%   [sirDb, Y, X, H] = ofdm_sir(hc, N, Ncp, S, M)
%
%   Input
%     hc  : channel impulse response (column, sampled at the OFDM rate)
%     N   : FFT size,  Ncp : CP length,  S : number of OFDM symbols
%     M   : QAM order of the random data
%
%   Output
%     sirDb : sum|H X|^2 / sum|Y - H X|^2 over all symbols except the first
%             (the first symbol has no predecessor to interfere with it)
%     Y, X  : received and transmitted subcarrier values (N-by-S)
%     H     : channel frequency response on the subcarriers, H = FFT(hc, N)
%
%   With a CP at least as long as the channel memory (Ncp >= L-1),
%   Y = H .* X exactly and the SIR is infinite (limited by round-off).
%
%   Author : PARK, SEHO

    X = reshape(qam_mapper(info_source(N*S*log2(M)), M), N, S);
    y = conv(ofdm_mod(X, Ncp), hc);
    Y = ofdm_demod(y, N, Ncp, S);
    H = fft(hc, N);
    D = Y(:, 2:end) - H .* X(:, 2:end);           % ISI + ICI
    sirDb = 10*log10(sum(abs(H .* X(:, 2:end)).^2, 'all') / sum(abs(D).^2, 'all'));
end
