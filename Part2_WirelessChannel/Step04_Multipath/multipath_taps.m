function g = multipath_taps(PdB)
%MULTIPATH_TAPS  One random realization of Rayleigh-faded path gains.
%
%   g = multipath_taps(PdB)
%
%   Input
%     PdB : 1-by-L average path powers [dB]
%
%   Output
%     g   : 1-by-L complex path gains alpha_l e^{j theta_l}
%           each path ~ CN(0, P_l), total average power sum P_l = 1
%
%   Each path is the sum of many unresolvable scattered waves, so its
%   complex gain is Gaussian (amplitude Rayleigh, phase uniform);
%   see Step 7. Different paths fade independently.
%
%   Author : PARK, SEHO

    P = 10.^(PdB/10);
    P = P / sum(P);                                   % normalize total power
    g = sqrt(P/2) .* (randn(size(P)) + 1j*randn(size(P)));
end
