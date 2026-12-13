function Y = nr_ofdm_demod(y, cfg, start1)
%NR_OFDM_DEMOD  CP removal + FFT for the 14 symbols of a slot.
%
%   Y = nr_ofdm_demod(y, cfg, start1)
%   start1 : first sample of the FFT window of symbol 1
%   Y      : Nsc-by-NR-by-14 used subcarriers (FFT / sqrt(N))
%
%   Author : PARK, SEHO

    NR = size(y, 1);
    Y = zeros(cfg.Nsc, NR, cfg.nSym);
    for m = 1:cfg.nSym
        s0 = start1 + (m-1)*cfg.Ls;
        F  = fft(y(:, s0:s0 + cfg.N - 1), [], 2) / sqrt(cfg.N);
        Y(:, :, m) = F(:, cfg.bins).';
    end
end
