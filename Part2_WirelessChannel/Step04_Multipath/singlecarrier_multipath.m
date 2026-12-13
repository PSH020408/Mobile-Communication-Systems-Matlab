function [r, evmPct, h1] = singlecarrier_multipath(s, tau, g, Rs, cfg)
%SINGLECARRIER_MULTIPATH  Part 1 single-carrier link over a multipath channel.
%
%   [r, evmPct, h1] = singlecarrier_multipath(s, tau, g, Rs, cfg)
%
%   Input
%     s      : N-by-1 transmitted QAM symbols (unit average power)
%     tau, g : path delays [s] and complex gains
%     Rs     : symbol rate [symbols/s]
%     cfg    : struct with sps, span, alpha (Part 1 pulse shaping)
%
%   Output
%     r      : N-by-1 symbol samples after the matched filter and a
%              ONE-TAP correction (single complex gain, no equalizer)
%     evmPct : EVM of r w.r.t. s [%]  (noiseless -> pure ISI distortion)
%     h1     : the one-tap gain (received signal amplitude of this realization)
%
%   Chain:  RRC -> multipath FIR -> matched filter -> sample -> r / h_1tap
%   Timing: the sampling instant is chosen (genie) inside the channel
%   delay span to maximize the correlation with the sent symbols - a pure
%   delay is then just a time shift, exactly as a synchronizer would do.
%   The one-tap gain is the least-squares fit  h = (s' r0)/(s' s): the
%   best a receiver can do if it treats the channel as flat. Whatever
%   error remains is caused by frequency selectivity (ISI).
%
%   Author : PARK, SEHO

    h  = rrc_pulse(cfg.alpha, cfg.span, cfg.sps);
    x  = pulse_shaper(s, h, cfg.sps);

    fs = Rs * cfg.sps;
    [hc, D] = multipath_fir(tau, g, fs);
    y  = conv(x, hc);

    % matched filter once, then search the best sampling offset
    [~, z, idx0] = rx_matched_filter(y, h, cfg.sps, numel(s), 0);
    offs   = D + (0:ceil(max(tau)*fs));                   % candidate offsets [samples]
    metric = zeros(size(offs));
    for k = 1:numel(offs)
        metric(k) = abs(s' * z(idx0 + offs(k)));
    end
    [~, kBest] = max(metric);
    r0 = z(idx0 + offs(kBest));
    h1 = (s' * r0) / (s' * s);                            % one-tap LS gain
    r  = r0 / h1;

    evmPct = 100 * sqrt(mean(abs(r - s).^2) / mean(abs(s).^2));
end
