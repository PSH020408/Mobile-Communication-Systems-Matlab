function [y, Htrue, info] = tdl_mimo_channel(x, cfg, ch)
%TDL_MIMO_CHANNEL  Time-varying MIMO TDL channel + delay + CFO + noise.
%
%   [y, Htrue, info] = tdl_mimo_channel(x, cfg, ch)
%
%   x  : NT-by-L transmitted samples (one slot)
%   ch : struct with fields
%        profile  'TDLA30' | 'TDLB100' | 'TDLC300'
%        speed    UE speed [km/h]  -> fd = v fc / c
%        NR       receive antennas
%        lead     samples of noise before the slot (unknown to the receiver)
%        cfo      carrier frequency offset [Hz]
%        N0       noise variance per sample (= per RE, unitary FFT)
%
%   Model
%     - TDL delays rounded to the sample grid (Ts = 65 ns); taps that fall
%       into the same sample are merged (powers add). Profile power sum = 1.
%     - Every (Rx, Tx, tap) fades independently with a Jakes spectrum
%       (jakes_fading, Part 2). The taps are evaluated at the middle of each
%       OFDM symbol and kept constant inside the symbol: the channel changes
%       from symbol to symbol (what DMRS tracking sees); the intra-symbol
%       ICI is small at these speeds (HW 2, Extension 2) and is neglected.
%     - y = sum_t h_{r,t} * x_t (piecewise linear convolution), then CFO
%       exp(j 2 pi cfo n / fs) and complex AWGN.
%
%   Htrue : Nsc-by-NR-by-NT-by-14 frequency response on the used subcarriers
%           for a window that starts exactly at the end of the CP.
%
%   Author : PARK, SEHO

    [NT, L] = size(x);
    NR = ch.NR;
    [tauNs, PdB] = tdl_profile(ch.profile);
    d  = round(tauNs * 1e-9 * cfg.fs);              % delays in samples
    [dU, ~, g] = unique(d);
    P  = accumarray(g(:), 10.^(PdB(:)/10));
    P  = P / sum(P);
    nT = numel(dU);  Lh = max(dU) + 1;
    fd = ch.speed/3.6 * cfg.fc / 3e8;

    % tap gains at the middle of every symbol: NR x NT x nT x nSym
    tMid = ((0:cfg.nSym-1) + 0.5) * cfg.Ls / cfg.fs;
    G = zeros(NR, NT, nT, cfg.nSym);
    for r = 1:NR
        for t = 1:NT
            for l = 1:nT
                G(r, t, l, :) = sqrt(P(l)) * jakes_fading(fd, tMid, 32);
            end
        end
    end

    % piecewise convolution
    y = zeros(NR, ch.lead + L + Lh + 64);
    for m = 1:cfg.nSym
        idx = (m-1)*cfg.Ls + (1:cfg.Ls);
        for r = 1:NR
            acc = zeros(1, cfg.Ls + Lh - 1);
            for t = 1:NT
                h = zeros(1, Lh);
                h(dU + 1) = squeeze(G(r, t, :, m));
                acc = acc + conv(x(t, idx), h);
            end
            pos = ch.lead + idx(1) - 1 + (1:numel(acc));
            y(r, pos) = y(r, pos) + acc;
        end
    end
    n = 0:size(y, 2) - 1;
    y = y .* exp(1j*2*pi*ch.cfo*n/cfg.fs);
    y = y + sqrt(ch.N0/2) * (randn(size(y)) + 1j*randn(size(y)));

    % true frequency response on the used subcarriers
    E = exp(-1j*2*pi*cfg.kIdx * dU(:).' / cfg.N);     % Nsc x nT
    Htrue = zeros(cfg.Nsc, NR, NT, cfg.nSym);
    for m = 1:cfg.nSym
        for r = 1:NR
            for t = 1:NT
                Htrue(:, r, t, m) = E * squeeze(G(r, t, :, m));
            end
        end
    end
    info = struct('fd', fd, 'delays', dU, 'P', P);
end
