function h = jakes_fading(fd, t, numPaths)
%JAKES_FADING  Time-varying Rayleigh fading (Clarke / Jakes sum of sinusoids).
%
%   h = jakes_fading(fd, t)
%   h = jakes_fading(fd, t, numPaths)
%
%   Input
%     fd       : maximum Doppler frequency [Hz]  (fd = v / lambda)
%     t        : time instants [s] (vector)
%     numPaths : (optional) number of scattered waves, default 64
%
%   Output
%     h        : complex channel gain at each t (same shape as t), E|h|^2 = 1
%
%   Model (lecture note 2, p.38-39: Doppler spread)
%     The receiver moves at speed v; wave m arrives from angle theta_m and
%     is shifted by fd cos(theta_m):
%       h(t) = 1/sqrt(Np) sum_m exp( j (2 pi fd cos(theta_m) t + phi_m) )
%     theta_m, phi_m ~ U[0, 2pi). Many waves -> h is complex Gaussian
%     (Rayleigh envelope) with autocorrelation J0(2 pi fd tau) and the
%     U-shaped Jakes Doppler spectrum.
%
%   Author : PARK, SEHO

    if nargin < 3, numPaths = 64; end
    theta = 2*pi*rand(numPaths, 1);
    phi   = 2*pi*rand(numPaths, 1);
    h = zeros(size(t));
    for m = 1:numPaths                           % loop: memory stays O(length(t))
        h = h + exp(1j*(2*pi*fd*cos(theta(m))*t + phi(m)));
    end
    h = h / sqrt(numPaths);
end
