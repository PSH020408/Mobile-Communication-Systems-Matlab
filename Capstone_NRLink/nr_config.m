function cfg = nr_config(varargin)
%NR_CONFIG  Parameters of the simplified 5G NR downlink link (capstone).
%
%   cfg = nr_config                     default (30 kHz SCS, 10 MHz, 24 PRB)
%   cfg = nr_config('dmrsAdd', false)   front-loaded DMRS only (one symbol)
%
%   Numerology (TS 38.211): SCS = 15 * 2^mu kHz, mu = 1 -> 30 kHz.
%   10 MHz channel at 30 kHz SCS -> 24 resource blocks x 12 = 288 subcarriers.
%   FFT size 512 -> fs = 512 * 30 kHz = 15.36 MHz.
%   Normal CP = 144 * 2^-mu * kappa * Tc -> 36 samples at this rate
%   (the slightly longer CP of the first symbol in every 0.5 ms is ignored).
%   One slot = 14 OFDM symbols = 0.5 ms.
%
%   Simplified slot layout (my own, NR-inspired):
%     symbol 1      : PSS (m-sequence, 127 subcarriers) for timing / cell ID
%     symbol 3      : DMRS (front-loaded, like DMRS type A position 2)
%     symbol 12     : additional DMRS (default ON, like dmrs-AdditionalPosition;
%                     it lets the receiver track Doppler and residual CFO)
%     other symbols : PDSCH data on all 288 subcarriers
%   DMRS ports use different combs (port 1: even, port 2: odd subcarriers),
%   like NR DMRS type 1 with two CDM groups.
%   Channel coding: rate-1/2 convolutional code (K = 7, [171 133]) as a
%   simple stand-in for NR LDPC, with a random bit interleaver.
%
%   Author : PARK, SEHO

    cfg.mu    = 1;
    cfg.scs   = 15e3 * 2^cfg.mu;
    cfg.N     = 512;
    cfg.fs    = cfg.N * cfg.scs;
    cfg.Ncp   = 36;
    cfg.Ls    = cfg.N + cfg.Ncp;                 % samples per OFDM symbol
    cfg.NRB   = 24;
    cfg.Nsc   = 12 * cfg.NRB;                    % 288 used subcarriers
    cfg.kIdx  = (-cfg.Nsc/2 : cfg.Nsc/2 - 1).';  % subcarrier numbers
    cfg.bins  = mod(cfg.kIdx, cfg.N) + 1;        % FFT bins of the used subcarriers
    cfg.nSym  = 14;
    cfg.slot  = 0.5e-3;
    cfg.fc    = 3.5e9;
    cfg.pssSym = 1;
    cfg.pssSc  = (-63:63).' + cfg.Nsc/2 + 1;     % 127 central subcarriers (indices 1..288)
    cfg.dmrsAdd = true;
    cfg.backoff = 6;                             % FFT window placed 6 samples early (inside the CP)
    cfg.trellis = poly2trellis(7, [171 133]);
    cfg.tblen   = 42;
    for i = 1:2:numel(varargin)
        cfg.(varargin{i}) = varargin{i+1};
    end
    if cfg.dmrsAdd, cfg.dmrsSym = [3 12]; else, cfg.dmrsSym = 3; end
    cfg.dataSym = setdiff(1:cfg.nSym, [cfg.pssSym cfg.dmrsSym]);
end
