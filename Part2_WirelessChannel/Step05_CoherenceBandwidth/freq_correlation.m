function R = freq_correlation(df, tau, PdB)
%FREQ_CORRELATION  Frequency correlation function of a WSSUS multipath channel.
%
%   R = freq_correlation(df, tau, PdB)
%
%   Input
%     df  : frequency separations [Hz]
%     tau : path delays [s]
%     PdB : average path powers [dB]
%
%   Output
%     R   : normalized correlation  E[H(f) H*(f+df)] / E|H(f)|^2
%           = sum_l P_l exp(j 2 pi df tau_l) / sum_l P_l
%
%   R is the Fourier transform of the power delay profile. The coherence
%   bandwidth Bc is the separation at which |R| drops to 0.9 or 0.5:
%   two tones closer than Bc fade together (lecture p.30).
%
%   Author : PARK, SEHO

    P = 10.^(PdB/10);
    P = P / sum(P);
    R = zeros(size(df));
    for l = 1:numel(tau)
        R = R + P(l) * exp(1j*2*pi*df*tau(l));
    end
end
