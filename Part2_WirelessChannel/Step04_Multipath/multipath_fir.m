function [hd, D] = multipath_fir(tau, g, fs, D)
%MULTIPATH_FIR  Discrete-time (sampled) multipath channel.
%
%   [hd, D] = multipath_fir(tau, g, fs)
%   [hd, D] = multipath_fir(tau, g, fs, D)
%
%   Input
%     tau : path delays [s] (need not be multiples of 1/fs)
%     g   : complex path gains
%     fs  : sampling rate of the simulation [Hz]
%     D   : (optional) number of leading samples kept before t = 0, default 8
%
%   Output
%     hd  : column vector, impulse response sampled at fs
%     D   : delay (in samples) of the t = 0 instant inside hd
%
%   Band-limited interpolation: a path with a fractional delay tau*fs is
%   represented by a shifted sinc,  hd[n] = sum_l g_l sinc(n - D - tau_l fs).
%   When all delays are much shorter than 1/fs, the sincs overlap and the
%   channel collapses into a single tap (frequency-flat case).
%
%   Author : PARK, SEHO

    if nargin < 4, D = 8; end
    L  = D + ceil(max(tau)*fs) + D + 1;
    n  = (0:L-1).';
    hd = zeros(L, 1);
    for l = 1:numel(tau)
        hd = hd + g(l) * sinc(n - D - tau(l)*fs);
    end
end
