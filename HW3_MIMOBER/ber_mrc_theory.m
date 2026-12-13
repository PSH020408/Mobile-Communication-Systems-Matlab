function Pb = ber_mrc_theory(L, snrDb)
%BER_MRC_THEORY  Exact BER of Gray QPSK with L-branch MRC in i.i.d. Rayleigh.
%
%   Pb = ber_mrc_theory(L, snrDb)
%
%   snrDb : average SNR per branch, Es/N0 (dB). For Gray QPSK each bit is a
%           BPSK decision with Eb/N0 = (Es/N0)/2.
%
%   Theory (Proakis, Digital Communications, ch. 14):
%     mu = sqrt( gb / (1 + gb) ),  gb = Eb/N0 per branch
%     Pb = ((1 - mu)/2)^L * sum_{l=0}^{L-1} C(L-1+l, l) ((1 + mu)/2)^l
%   High SNR:  Pb ~ C(2L-1, L) (1/(4 gb))^L   -> slope L (diversity order)
%
%   Also valid for L-antenna MRT (same effective SNR rho ||h||^2) and, with
%   the SNR reduced by 3 dB, for Alamouti 2 x (L/2).
%
%   Author : PARK, SEHO

    gb = 10.^(snrDb/10) / 2;
    mu = sqrt(gb ./ (1 + gb));
    Pb = zeros(size(gb));
    for l = 0:L-1
        Pb = Pb + nchoosek(L - 1 + l, l) * ((1 + mu)/2).^l;
    end
    Pb = ((1 - mu)/2).^L .* Pb;
end
