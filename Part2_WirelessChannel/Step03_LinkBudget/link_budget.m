function lb = link_budget(p)
%LINK_BUDGET  Downlink link budget and maximum allowable path loss (MAPL).
%
%   lb = link_budget(p)
%
%   Input (struct p)
%     Ptx_dBm       : transmit power [dBm]
%     Gtx_dBi       : Tx antenna gain [dBi]
%     Grx_dBi       : Rx antenna gain [dBi]
%     Lcable_dB     : feeder / cable loss [dB]
%     Lbody_dB      : body / penetration loss [dB]
%     BW_Hz         : noise bandwidth [Hz]
%     NF_dB         : receiver noise figure [dB]
%     SNRreq_dB     : SNR required by the modulation & coding [dB]
%     Mint_dB       : interference margin [dB]
%     Mshadow_dB    : shadowing margin [dB]
%
%   Output (struct lb)
%     EIRP_dBm, noise_dBm, sens_dBm, MAPL0_dB (without shadow margin), MAPL_dB
%
%   Relations (lecture note 2, p.21 - coverage design)
%     Noise floor   N   = -174 dBm/Hz + 10 log10(BW) + NF
%     Sensitivity   S   = N + SNR_req
%     EIRP              = Ptx + Gtx - Lcable
%     MAPL              = EIRP + Grx - Lbody - S - M_int - M_shadow
%   A user is in coverage while PL(d) <= MAPL.
%
%   Author : PARK, SEHO

    lb.EIRP_dBm  = p.Ptx_dBm + p.Gtx_dBi - p.Lcable_dB;
    lb.noise_dBm = -174 + 10*log10(p.BW_Hz) + p.NF_dB;
    lb.sens_dBm  = lb.noise_dBm + p.SNRreq_dB;
    lb.MAPL0_dB  = lb.EIRP_dBm + p.Grx_dBi - p.Lbody_dB - lb.sens_dBm - p.Mint_dB;
    lb.MAPL_dB   = lb.MAPL0_dB - p.Mshadow_dB;
end
