function [n_hat, sigma_hat] = fit_pathloss(d, PL_dB, fc, d0)
%FIT_PATHLOSS  Estimate the path loss exponent and shadowing std from data.
%
%   [n_hat, sigma_hat] = fit_pathloss(d, PL_dB, fc)
%   [n_hat, sigma_hat] = fit_pathloss(d, PL_dB, fc, d0)
%
%   Input
%     d, PL_dB : measured distances [m] and path losses [dB]
%     fc       : carrier frequency [Hz]
%     d0       : (optional) reference distance [m], default 1 m
%
%   Output
%     n_hat     : estimated path loss exponent
%     sigma_hat : estimated shadowing standard deviation [dB]
%
%   Method (close-in reference model, minimum mean-square error fit,
%   as in MacCartney et al., Globecom 2013 - lecture p.12)
%     y_i = PL_i - PL_F(d0),   a_i = 10 log10(d_i/d0)
%     minimize sum (y_i - n a_i)^2   ->   n_hat = sum(a_i y_i) / sum(a_i^2)
%     sigma_hat = RMS of the residual  y_i - n_hat a_i
%
%   Author : PARK, SEHO

    if nargin < 4, d0 = 1; end
    y = PL_dB(:) - friis_pathloss(d0, fc);
    a = 10*log10(d(:) / d0);

    n_hat     = sum(a .* y) / sum(a.^2);
    sigma_hat = sqrt(mean((y - n_hat*a).^2));
end
