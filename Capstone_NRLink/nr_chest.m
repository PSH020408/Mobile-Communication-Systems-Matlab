function Hh = nr_chest(Y, dmrs, cfg)
%NR_CHEST  DMRS-based least-squares channel estimation with interpolation.
%
%   Hh = nr_chest(Y, dmrs, cfg)
%
%   Y    : Nsc-by-NR-by-14 received grid
%   dmrs : Nsc-by-14-by-NT transmitted DMRS (0 where the port is silent)
%   Hh   : Nsc-by-NR-by-NT-by-14 channel estimate
%
%   1) LS on the DMRS comb of each port:  H_ls(k) = Y(k) / D(k)
%      (ports use different combs -> no interference between ports)
%   2) Frequency: linear interpolation between the comb positions
%      (spacing 2 subcarriers = 60 kHz << coherence bandwidth).
%   3) Time: one DMRS symbol -> hold for the whole slot;
%            two DMRS symbols -> inter-/extrapolation of magnitude and phase
%            separately (a residual CFO or Doppler shift rotates H at a
%            constant rate, so the phase is interpolated linearly).
%
%   Author : PARK, SEHO

    [Nsc, NR, ~] = size(Y);
    NT = size(dmrs, 3);
    ds = cfg.dmrsSym;
    Hd = zeros(Nsc, NR, NT, numel(ds));
    for p = 1:NT
        for j = 1:numel(ds)
            sc = find(dmrs(:, ds(j), p) ~= 0);
            for r = 1:NR
                ls = Y(sc, r, ds(j)) ./ dmrs(sc, ds(j), p);
                Hd(:, r, p, j) = interp1(sc, ls, (1:Nsc).', 'linear', 'extrap');
            end
        end
    end
    Hh = zeros(Nsc, NR, NT, cfg.nSym);
    for m = 1:cfg.nSym
        if numel(ds) == 1
            Hh(:, :, :, m) = Hd(:, :, :, 1);
        else
            w = (m - ds(1)) / (ds(2) - ds(1));
            H1 = Hd(:, :, :, 1);  H2 = Hd(:, :, :, 2);
            dphi = angle(H2 .* conj(H1));                       % rotation between the DMRS symbols
            Hh(:, :, :, m) = ((1 - w) * abs(H1) + w * abs(H2)) .* exp(1j*(angle(H1) + w * dphi));
        end
    end
end
