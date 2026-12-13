function PL_dB = logdist_pathloss(d, fc, n, d0)
%LOGDIST_PATHLOSS  Generalized log-distance path loss model.
%
%   PL_dB = logdist_pathloss(d, fc, n)
%   PL_dB = logdist_pathloss(d, fc, n, d0)
%
%   Input
%     d   : Tx-Rx distance [m]
%     fc  : carrier frequency [Hz]
%     n   : path loss exponent (2 = free space, 2.7-5 = urban, ...)
%     d0  : (optional) reference distance [m], default 1 m
%
%   Output
%     PL_dB : path loss [dB] (positive loss)
%
%   Model (lecture note 2, p.11)
%     PL(d) = PL_F(d0) + 10 n log10(d / d0)
%     PL_F(d0): free-space loss at the close-in reference distance d0.
%     Beyond d0 the loss grows by 10n dB per decade of distance.
%
%   Author : PARK, SEHO

    if nargin < 4, d0 = 1; end
    PL_dB = friis_pathloss(d0, fc) + 10*n*log10(d / d0);
end
