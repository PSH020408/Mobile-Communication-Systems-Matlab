function PL_dB = shadowing_pathloss(d, fc, n, sigma_dB, d0)
%SHADOWING_PATHLOSS  Log-distance path loss with log-normal shadowing.
%
%   PL_dB = shadowing_pathloss(d, fc, n, sigma_dB)
%   PL_dB = shadowing_pathloss(d, fc, n, sigma_dB, d0)
%
%   Input
%     d        : distances [m] (one independent shadowing value per element)
%     fc       : carrier frequency [Hz]
%     n        : path loss exponent
%     sigma_dB : shadowing standard deviation [dB]
%     d0       : (optional) reference distance [m], default 1 m
%
%   Output
%     PL_dB    : path loss [dB] including shadowing
%
%   Model (lecture note 2, p.18)
%     PL(d) = PL_F(d0) + 10 n log10(d/d0) + X_sigma,   X_sigma ~ N(0, sigma^2) [dB]
%     X_sigma is Gaussian in dB -> the linear power gain is log-normal.
%
%   Author : PARK, SEHO

    if nargin < 5, d0 = 1; end
    PL_dB = logdist_pathloss(d, fc, n, d0) + sigma_dB * randn(size(d));
end
