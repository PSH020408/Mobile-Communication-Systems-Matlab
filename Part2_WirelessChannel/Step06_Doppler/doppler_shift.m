function fD = doppler_shift(v_kmh, fc, theta_deg)
%DOPPLER_SHIFT  Doppler shift of one path.
%
%   fD = doppler_shift(v_kmh, fc)             maximum Doppler (theta = 0)
%   fD = doppler_shift(v_kmh, fc, theta_deg)
%
%   fD = (v / lambda) cos(theta),  lambda = c / fc   (lecture p.38)
%
%   Author : PARK, SEHO

    if nargin < 3, theta_deg = 0; end
    c  = 299792458;
    v  = v_kmh / 3.6;                             % km/h -> m/s
    fD = v * fc / c * cosd(theta_deg);
end
