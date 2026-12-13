function PL_dB = friis_pathloss(d, fc, Gt_dB, Gr_dB)
%FRIIS_PATHLOSS  Free-space path loss from the Friis transmission law.
%
%   PL_dB = friis_pathloss(d, fc)
%   PL_dB = friis_pathloss(d, fc, Gt_dB, Gr_dB)
%
%   Input
%     d      : Tx-Rx distance [m] (scalar or array)
%     fc     : carrier frequency [Hz]
%     Gt_dB  : (optional) Tx antenna gain [dBi], default 0
%     Gr_dB  : (optional) Rx antenna gain [dBi], default 0
%
%   Output
%     PL_dB  : path loss [dB], expressed as a POSITIVE loss  PL = -10 log10(Pr/Pt)
%
%   Model (lecture note 2, p.8-9)
%     Pr/Pt = Gt Gr ( lambda / (4 pi d) )^2,   lambda = c / fc
%     -> PL [dB] = 20 log10(4 pi d / lambda) - Gt[dBi] - Gr[dBi]
%     The lecture writes the same quantity as a gain (negative dB);
%     here the sign is flipped so that "larger number = more loss".
%
%   Author : PARK, SEHO

    if nargin < 3, Gt_dB = 0; end
    if nargin < 4, Gr_dB = 0; end

    c      = 299792458;                       % speed of light [m/s]
    lambda = c / fc;                          % wavelength [m]
    PL_dB  = 20*log10(4*pi*d / lambda) - Gt_dB - Gr_dB;
end
