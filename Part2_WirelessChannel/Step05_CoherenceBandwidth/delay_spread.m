function [tauMean, tauRms, tauMax] = delay_spread(tau, PdB)
%DELAY_SPREAD  Mean excess delay, RMS delay spread and maximum delay.
%
%   [tauMean, tauRms, tauMax] = delay_spread(tau, PdB)
%
%   Input
%     tau : path delays [s]
%     PdB : average path powers [dB]
%
%   Output
%     tauMean : mean excess delay  sum(P tau) / sum(P)
%     tauRms  : RMS delay spread   sqrt( sum(P tau^2)/sum(P) - tauMean^2 )
%     tauMax  : maximum excess delay (last path)
%
%   The RMS delay spread is the "width" of the power delay profile;
%   the coherence bandwidth is inversely proportional to it.
%
%   Author : PARK, SEHO

    P       = 10.^(PdB/10);
    P       = P / sum(P);
    tauMean = sum(P .* tau);
    tauRms  = sqrt(sum(P .* tau.^2) - tauMean^2);
    tauMax  = max(tau) - min(tau);
end
