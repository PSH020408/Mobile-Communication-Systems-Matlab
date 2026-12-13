function a = ula_steering(N, thetaDeg, d)
%ULA_STEERING  Steering vector of a uniform linear array.
%
%   a = ula_steering(N, thetaDeg)
%   a = ula_steering(N, thetaDeg, d)
%
%   Input
%     N        : number of antennas
%     thetaDeg : direction(s) of arrival [deg], 0 = broadside (row vector allowed)
%     d        : (optional) element spacing in wavelengths, default 0.5
%
%   Output
%     a        : N-by-numel(thetaDeg), a_n(theta) = exp(j 2 pi d n sin(theta)), n = 0..N-1
%
%   A plane wave from angle theta reaches element n with an extra path
%   length n d sin(theta) (in wavelengths), i.e. a phase shift 2 pi n d sin(theta).
%
%   Author : PARK, SEHO

    if nargin < 3, d = 0.5; end
    n = (0:N-1).';
    a = exp(1j*2*pi*d*n*sind(thetaDeg(:).'));
end
