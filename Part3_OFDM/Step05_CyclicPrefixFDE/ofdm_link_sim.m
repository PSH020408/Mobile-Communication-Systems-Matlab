function res = ofdm_link_sim(EbN0_dB, cfg)
%OFDM_LINK_SIM  Monte Carlo simulation of an OFDM link over a multipath channel.
%
%   res = ofdm_link_sim(EbN0_dB, cfg)
%
%   Chain
%     bits -> QAM -> IFFT + CP -> multipath channel + AWGN -> CP removal + FFT
%     -> one-tap equalizer Y/H (channel known) -> ML detector
%
%   cfg fields
%     M, N, Ncp, fs      : QAM order, FFT size, CP length, sampling rate [Hz]
%     pdp                : 'PedA' or 'VehA' (Part 2, Step 4); one channel
%                          realization per frame (block fading)
%     symbolsPerFrame    : OFDM symbols per frame
%     minErrors, maxBits, minFrames : simulation length control
%
%   Output (struct): ber, bitErr, numBits
%
%   Notes
%     - Eb counts the data only; the CP overhead is reported separately.
%     - The channel length must not exceed Ncp + 1 samples (checked).
%
%   Author : PARK, SEHO

    M = cfg.M;  N = cfg.N;  S = cfg.symbolsPerFrame;
    if ~isfield(cfg, 'minFrames'), cfg.minFrames = 1; end
    EsN0 = ebn0_to_esn0(EbN0_dB, M, 1);
    [tau, PdB] = pdp_model(cfg.pdp);
    nBitsFrame = N * S * log2(M);

    bitErr = 0;  nBits = 0;  nFrames = 0;
    while (bitErr < cfg.minErrors || nFrames < cfg.minFrames) && nBits < cfg.maxBits
        nFrames = nFrames + 1;

        % ---------------- transmitter ----------------
        bits = info_source(nBitsFrame);
        X = reshape(qam_mapper(bits, M), N, S);
        x = ofdm_mod(X, cfg.Ncp);

        % ---------------- channel ----------------
        hc = multipath_fir(tau, multipath_taps(PdB), cfg.fs, 2);
        if numel(hc) - 1 > cfg.Ncp
            error('Channel memory (%d) exceeds the CP (%d).', numel(hc)-1, cfg.Ncp);
        end
        y = awgn_channel(conv(x, hc), EsN0);

        % ---------------- receiver ----------------
        Y  = ofdm_demod(y, N, cfg.Ncp, S);
        H  = fft(hc, N);
        Z  = Y ./ H;                                % one-tap equalizer
        rx = ml_detector(Z(:), M);

        bitErr = bitErr + sum(rx ~= bits);
        nBits  = nBits + nBitsFrame;
    end
    res.ber     = bitErr / nBits;
    res.bitErr  = bitErr;
    res.numBits = nBits;
end
