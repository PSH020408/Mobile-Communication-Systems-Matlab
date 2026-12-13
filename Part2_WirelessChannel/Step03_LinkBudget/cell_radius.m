function R = cell_radius(MAPL_dB, fc, n, d0)
%CELL_RADIUS  Distance at which the log-distance path loss equals the MAPL.
%
%   R = cell_radius(MAPL_dB, fc, n)
%   R = cell_radius(MAPL_dB, fc, n, d0)
%
%   Inverse of PL(d) = PL_F(d0) + 10 n log10(d/d0):
%       R = d0 * 10^( (MAPL - PL_F(d0)) / (10 n) )
%
%   Author : PARK, SEHO

    if nargin < 4, d0 = 1; end
    R = d0 * 10.^((MAPL_dB - friis_pathloss(d0, fc)) / (10*n));
end
