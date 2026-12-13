function [r, z, idx] = rx_matched_filter(y, h, sps, numSym, offset)
%RX_MATCHED_FILTER  Matched filtering and symbol-rate sampling.
%
%   [r, z, idx] = rx_matched_filter(y, h, sps, numSym)
%   [r, z, idx] = rx_matched_filter(y, h, sps, numSym, offset)
%
%   Input
%     y      : received waveform (output of the channel)
%     h      : Tx pulse-shaping filter (unit energy, length L)
%     sps    : samples per symbol
%     numSym : number of transmitted symbols
%     offset : (optional) timing offset in samples, default 0
%
%   Output
%     r      : numSym-by-1 symbol samples (input of the detector)
%     z      : full matched-filter output waveform
%     idx    : sample indices of z that were taken
%
%   Operation
%     1) Matched filter: h_MF(t) = h*(-t)  (time-reversed conjugate)
%        -> maximizes the SNR at the sampling instant
%     2) Downsampling: take one sample per symbol at t = nT + total delay
%        Total delay = Tx delay (L-1)/2 + Rx delay (L-1)/2 = L-1 samples
%
%   Author : PARK, SEHO

    if nargin < 5
        offset = 0;
    end

    hMF   = flipud(conj(h(:)));             % matched filter
    z     = conv(y, hMF);

    delay = numel(h) - 1;                   % Tx + Rx filter delay
    idx   = delay + 1 + offset + (0:numSym-1).' * sps;
    r     = z(idx);
end
