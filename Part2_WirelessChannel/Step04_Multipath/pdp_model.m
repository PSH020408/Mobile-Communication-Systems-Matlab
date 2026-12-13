function [tau, PdB] = pdp_model(name)
%PDP_MODEL  Power delay profiles of standard multipath channel models.
%
%   [tau, PdB] = pdp_model(name)
%
%   Input
%     name : 'PedA' (ITU-R M.1225 Pedestrian A) or 'VehA' (Vehicular A)
%
%   Output
%     tau  : 1-by-L path delays [s]
%     PdB  : 1-by-L average path powers [dB] (relative to the first path)
%
%   Model (lecture note 2, p.25)
%     h(t) = sum_l alpha_l e^{j theta_l} delta(t - tau_l)
%     The PDP gives the average power E|alpha_l|^2 of each path.
%     Pedestrian A: short delays (a few hundred ns) -> nearly flat.
%     Vehicular A : delays up to 2.5 us -> strongly frequency selective.
%     (The tap powers of Vehicular A, 0/-1/-9/-10/-15/-20 dB, are the same
%      as the ISI channel used in the course's OFDM example code.)
%
%   Author : PARK, SEHO

    switch name
        case 'PedA'
            tau = [0 110 190 410] * 1e-9;
            PdB = [0 -9.7 -19.2 -22.8];
        case 'VehA'
            tau = [0 310 710 1090 1730 2510] * 1e-9;
            PdB = [0 -1 -9 -10 -15 -20];
        otherwise
            error('Unknown PDP model "%s".', name);
    end
end
