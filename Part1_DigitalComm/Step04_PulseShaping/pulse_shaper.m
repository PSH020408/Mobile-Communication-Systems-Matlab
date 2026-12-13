function x = pulse_shaper(symbols, h, sps)
%PULSE_SHAPER  Upsample symbols and filter them with a pulse-shaping filter.
%
%   x = pulse_shaper(symbols, h, sps)
%
%   Input
%     symbols : N-by-1 complex symbols
%     h       : pulse-shaping filter impulse response (column)
%     sps     : samples per symbol
%
%   Output
%     x       : transmitted baseband waveform, length N*sps + numel(h) - 1
%
%   Operation
%     1) Upsampling: insert (sps-1) zeros after each symbol
%        -> an impulse train  sum_n s[n] delta(t - nT)
%     2) Filtering:  x(t) = sum_n s[n] h(t - nT)   (convolution with h)
%
%   Author : PARK, SEHO

    N  = numel(symbols);
    up = zeros(N*sps, 1);
    up(1:sps:end) = symbols;        % 1:sps:end = indices 1, 1+sps, 1+2*sps, ...

    x = conv(up, h);                % full convolution
end
