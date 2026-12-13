function Ps = ser_theory(M, EsN0_dB, channel)
%SER_THEORY  Theoretical symbol error rate of square M-QAM.
%
%   Ps = ser_theory(M, EsN0_dB)              AWGN
%   Ps = ser_theory(M, EsN0_dB, 'rayleigh')  flat Rayleigh fading, perfect CSI
%
%   Theory
%     AWGN (gamma = Es/N0):
%       p  = 2 (1 - 1/sqrt(M)) Q( sqrt(3 gamma / (M - 1)) )   (one PAM axis)
%       Ps = 1 - (1 - p)^2
%     Rayleigh: the instantaneous SNR gamma |h|^2 is exponential with mean
%       gamma, so  Ps = integral_0^inf Ps_AWGN(g) exp(-g/gamma)/gamma dg
%     Q(x) = 0.5 erfc(x / sqrt(2))  (no toolbox function needed)
%
%   Author : PARK, SEHO

    if nargin < 3, channel = 'awgn'; end
    Q   = @(x) 0.5 * erfc(x / sqrt(2));
    Paw = @(g) 1 - (1 - 2*(1 - 1/sqrt(M)) * Q(sqrt(3*g/(M - 1)))).^2;
    gam = 10.^(EsN0_dB/10);
    Ps  = zeros(size(gam));
    for i = 1:numel(gam)
        switch lower(channel)
            case 'awgn'
                Ps(i) = Paw(gam(i));
            case 'rayleigh'
                Ps(i) = integral(@(g) Paw(g) .* exp(-g/gam(i)) / gam(i), 0, Inf);
            otherwise
                error('channel must be ''awgn'' or ''rayleigh''.');
        end
    end
    Ps = max(Ps, realmin);   % keep log10(Ps) finite when erfc underflows (fzero on log scale)
end
