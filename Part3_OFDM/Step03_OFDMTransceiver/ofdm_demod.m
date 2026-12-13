function Y = ofdm_demod(y, N, Ncp, S)
%OFDM_DEMOD  OFDM demodulator: CP removal and FFT per symbol.
%
%   Y = ofdm_demod(y, N, Ncp, S)
%
%   Input
%     y   : received serial signal (at least (N+Ncp)*S samples; extra
%           samples at the end, e.g. the channel tail, are ignored)
%     N   : FFT size (number of subcarriers)
%     Ncp : cyclic prefix length
%     S   : number of OFDM symbols
%
%   Output
%     Y   : N-by-S matrix of received subcarrier values
%
%   Operation
%     serial -> parallel, drop the first Ncp samples of every symbol,
%     Y_s[k] = FFT{y_s}[k] / sqrt(N)   (unitary, matches ofdm_mod)
%
%   Author : PARK, SEHO

    yb = reshape(y(1:(N+Ncp)*S), N+Ncp, S);    % one OFDM symbol per column
    yb = yb(Ncp+1:end, :);                     % CP removal
    Y  = fft(yb, N, 1) / sqrt(N);
end
