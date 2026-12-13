function H = multipath_freq_response(f, tau, g)
%MULTIPATH_FREQ_RESPONSE  Frequency response of a multipath channel.
%
%   H = multipath_freq_response(f, tau, g)
%
%   Input
%     f   : frequencies [Hz] (baseband, any shape)
%     tau : path delays [s]
%     g   : complex path gains
%
%   Output
%     H   : H(f) = sum_l g_l exp(-j 2 pi f tau_l)
%
%   Each delayed path adds a linear phase across frequency; paths add
%   constructively at some frequencies and destructively at others,
%   which creates frequency-selective fading (lecture p.27-31).
%
%   Author : PARK, SEHO

    H = zeros(size(f));
    for l = 1:numel(tau)
        H = H + g(l) * exp(-1j*2*pi*f*tau(l));
    end
end
