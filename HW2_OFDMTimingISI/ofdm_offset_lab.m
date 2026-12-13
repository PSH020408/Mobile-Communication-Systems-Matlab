function res = ofdm_offset_lab(cfg)
%OFDM_OFFSET_LAB  OFDM link with a timing offset, optional CP and multipath.
%
%   res = ofdm_offset_lab(cfg)
%
%   cfg fields (defaults in brackets)
%     N        : number of subcarriers                          [128]
%     Ncp      : cyclic prefix length in samples, 0 = no CP      [0]
%     nBlk     : number of OFDM blocks that are analysed         [3]
%     offset   : FFT window offset in samples                    [0]
%                negative = window starts early, positive = late
%     ch       : channel impulse response (sample-spaced taps)  [1]
%     comp     : true -> remove the timing phase ramp            [false]
%     eq       : true -> also divide by the channel H_k          [false]
%     seed     : random seed for the QPSK data                   [1]
%
%   res fields
%     X, Y     : N-by-nBlk transmitted / received subcarrier symbols
%     sirDb    : SIR = |a|^2 sum|X|^2 / sum|Y - a X|^2, a = best common gain
%                clipped to [-30, 100] dB (100 = exact, -30 = useless)
%     tx, rx   : time-domain streams, winStart: first sample of each window
%
%   Model
%     - nBlk + 2 blocks are sent; the first and the last are guard blocks so
%       that every analysed block has real neighbours (no wrap-around).
%     - Tx: x_b = sqrt(N) IFFT(X_b), CP = last Ncp samples of x_b.
%     - Channel: linear convolution with ch (no noise: only the effect of
%       timing and ISI is studied).
%     - Rx: block b is read from sample (b-1)(N+Ncp) + Ncp + 1 + offset,
%       FFT / sqrt(N).
%     - Compensation: a window that starts tau samples late is a cyclic shift
%       of the block (as long as it stays inside the CP-protected part), so
%         Y_k = H_k X_k exp(+j 2 pi k tau / N)
%       -> multiply by exp(-j 2 pi k tau / N) and divide by H_k = FFT(ch).
%
%   Author : PARK, SEHO

    d = struct('N', 128, 'Ncp', 0, 'nBlk', 3, 'offset', 0, 'ch', 1, ...
               'comp', false, 'eq', false, 'seed', 1);
    f = fieldnames(d);
    for i = 1:numel(f)
        if ~isfield(cfg, f{i}), cfg.(f{i}) = d.(f{i}); end
    end
    N = cfg.N;  Ncp = cfg.Ncp;  B = cfg.nBlk + 2;

    % --- transmitter ---------------------------------------------------
    rs = RandStream('mt19937ar', 'Seed', cfg.seed);
    Xall = ((2*randi(rs, [0 1], N, B) - 1) + 1j*(2*randi(rs, [0 1], N, B) - 1)) / sqrt(2);
    tx = zeros((N + Ncp)*B, 1);
    for b = 1:B
        x = ifft(Xall(:, b)) * sqrt(N);
        tx((b-1)*(N+Ncp) + (1:N+Ncp)) = [x(N-Ncp+1:N); x];
    end

    % --- channel -------------------------------------------------------
    rx = conv(tx, cfg.ch(:));

    % --- receiver ------------------------------------------------------
    k  = (0:N-1).';
    Hk = fft([cfg.ch(:); zeros(N - numel(cfg.ch), 1)]);   % column, also for a scalar channel
    X = Xall(:, 2:B-1);
    Y = zeros(N, cfg.nBlk);
    winStart = zeros(1, cfg.nBlk);
    for b = 2:B-1
        s0 = (b-1)*(N+Ncp) + Ncp + 1 + cfg.offset;
        winStart(b-1) = s0;
        Yb = fft(rx(s0:s0+N-1)) / sqrt(N);
        if cfg.comp, Yb = Yb .* exp(-1j*2*pi*k*cfg.offset/N); end
        if cfg.eq,   Yb = Yb ./ Hk; end
        Y(:, b-1) = Yb;
    end
    res.X = X;  res.Y = Y;  res.tx = tx;  res.rx = rx;  res.winStart = winStart;
    % SIR with the best common gain a_hat (as in Part 4): the useful part is
    % a_hat X, everything else (ISI, ICI, rotation left over) is interference.
    aHat = (X(:)' * Y(:)) / (X(:)' * X(:));
    res.aHat  = aHat;
    sir = 10*log10(abs(aHat)^2 * sum(abs(X(:)).^2) / max(sum(abs(Y(:) - aHat*X(:)).^2), eps));
    res.sirDb = min(max(sir, -30), 100);   % 100 dB = exact recovery, -30 dB = nothing left
end
