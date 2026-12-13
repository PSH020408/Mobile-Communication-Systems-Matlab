function res = link_simulation(EbN0_dB, M, useCoding, cfg)
%LINK_SIMULATION  Monte Carlo simulation of the complete Part 1 link.
%
%   res = link_simulation(EbN0_dB, M, useCoding, cfg)
%
%   Chain (Steps 1-8)
%     source -> [channel encoder] -> M-QAM -> RRC -> AWGN ->
%     matched filter -> ML detector -> [channel decoder] -> sink
%
%   Input
%     EbN0_dB   : energy per information bit over N0 [dB] (scalar)
%     M         : QAM order
%     useCoding : true -> (6,3) block code, false -> uncoded
%     cfg       : struct with fields
%                 G, H, sps, span, alpha, frameBits, minErrors, maxBits
%
%   Output (struct)
%     res.ber      : information BER (after decoding if coded)
%     res.berCh    : channel BER (coded bits, before decoding)
%     res.ser      : channel symbol error rate
%     res.bitErr   : number of information bit errors counted
%     res.numBits  : number of information bits simulated
%
%   Stopping rule
%     Frames are simulated until at least cfg.minErrors information bit
%     errors are counted (reliable estimate) or cfg.maxBits is reached.
%
%   Author : PARK, SEHO

    if useCoding
        [k, n] = size(cfg.G);
        Rc = k / n;
    else
        Rc = 1;
    end
    R    = log2(M);
    EsN0 = ebn0_to_esn0(EbN0_dB, M, Rc);
    h    = rrc_pulse(cfg.alpha, cfg.span, cfg.sps);

    bitErr = 0;  chErr = 0;  symErr = 0;
    nBits  = 0;  nCh   = 0;  nSym   = 0;

    while bitErr < cfg.minErrors && nBits < cfg.maxBits
        % ---- transmitter ----
        bits = info_source(cfg.frameBits);
        if useCoding
            txBits = channel_encoder(bits, cfg.G);
        else
            txBits = bits;
        end
        s = qam_mapper(txBits, M);
        x = pulse_shaper(s, h, cfg.sps);

        % ---- channel ----
        y = awgn_channel(x, EsN0);

        % ---- receiver ----
        r = rx_matched_filter(y, h, cfg.sps, numel(s));
        [rxBits, sHat] = ml_detector(r, M);
        if useCoding
            bitsHat = channel_decoder(rxBits, cfg.G, cfg.H);
        else
            bitsHat = rxBits;
        end

        % ---- error counting ----
        bitErr = bitErr + sum(bitsHat ~= bits);
        chErr  = chErr  + sum(rxBits  ~= txBits);
        symErr = symErr + sum(abs(sHat - s) > 1e-9);
        nBits  = nBits + numel(bits);
        nCh    = nCh   + numel(txBits);
        nSym   = nSym  + numel(s);
    end

    res.ber     = bitErr / nBits;
    res.berCh   = chErr  / nCh;
    res.ser     = symErr / nSym;
    res.bitErr  = bitErr;
    res.numBits = nBits;
    res.R       = R;
end
