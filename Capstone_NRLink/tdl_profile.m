function [tauNs, PdB] = tdl_profile(name)
%TDL_PROFILE  3GPP NR tapped-delay-line test channels (TS 38.521-4, B.2.1.1, FR1).
%
%   [tauNs, PdB] = tdl_profile(name)   name = 'TDLA30', 'TDLB100' or 'TDLC300'
%
%   The number in the name is the rms delay spread in ns. All taps are
%   Rayleigh. These are the profiles used in NR conformance tests
%   (e.g. TDLA30 = indoor / small cell, TDLC300 = urban macro).
%
%   Author : PARK, SEHO

    switch upper(name)
        case 'TDLA30'
            tauNs = [0 10 15 20 25 50 65 75 105 135 150 290];
            PdB   = [-15.5 0 -5.1 -5.1 -9.6 -8.2 -13.1 -11.5 -11.0 -16.2 -16.6 -26.2];
        case 'TDLB100'
            tauNs = [0 10 20 30 35 45 55 120 170 245 330 480];
            PdB   = [0 -2.2 -0.6 -0.6 -0.3 -1.2 -5.9 -2.2 -0.8 -6.3 -7.5 -7.1];
        case 'TDLC300'
            tauNs = [0 65 70 190 195 200 240 325 520 1045 1510 2595];
            PdB   = [-6.9 0 -7.7 -2.5 -2.4 -9.9 -8.0 -6.6 -7.1 -13.0 -14.2 -16.0];
        otherwise
            error('Unknown profile %s', name);
    end
end
