function [ber, nBits] = mimo_ber_sim(scheme, snrDb, opt)
%MIMO_BER_SIM  Monte Carlo BER of QPSK multi-antenna schemes over Rayleigh fading.
%
%   ber = mimo_ber_sim(scheme, snrDb, opt)
%
%   scheme
%     'mrc'      1 x NR  receive diversity, maximal ratio combining
%     'mrt'      NT x 1  transmit beamforming w = h* / ||h|| (CSI at Tx)
%     'alamouti' 2 x NR  Alamouti space-time block code (no CSI at Tx)
%     'zf_rx'    NT x NR spatial multiplexing, zero-forcing receiver
%     'mmse_rx'  NT x NR spatial multiplexing, linear MMSE receiver
%     'zf_tx'    N x N   spatial multiplexing, zero-forcing precoder
%
%   SNR convention (snrDb = Es/N0)
%     mrc     : each receive branch sees average SNR rho
%     mrt / alamouti : TOTAL transmit power 1, rho at a single Rx antenna
%     zf / mmse : every stream has energy 1 (total power NT); noise N0 per
%                 Rx antenna -> rho = SNR per stream
%
%   opt fields (defaults)
%     NT, NR   antenna numbers (scheme dependent defaults)
%     minErr   bit errors to collect per point            [300]
%     maxBits  maximum bits per point                     [4e6]
%     corrTx, corrRx  exponential correlation coefficient [0]
%                     R(i,j) = c^|i-j|,  H = Rr^1/2 Hw Rt^1/2
%     csiRho   MRT / ZF-Tx: Tx channel knowledge h_T = rho h + sqrt(1-rho^2) w  [1]
%     cbBits   MRT with NT = 2: co-phasing codebook w = [1; e^{j phi}]/sqrt(2),
%              phi from 2^cbBits values (LTE / NR Type-I style), 0 = ideal MRT [0]
%
%   Author : PARK, SEHO

    if nargin < 3, opt = struct(); end
    d = struct('NT', 1, 'NR', 1, 'minErr', 300, 'maxBits', 4e6, 'corrTx', 0, ...
               'corrRx', 0, 'csiRho', 1, 'cbBits', 0);
    f = fieldnames(d);
    for i = 1:numel(f)
        if ~isfield(opt, f{i}), opt.(f{i}) = d.(f{i}); end
    end
    NT = opt.NT;  NR = opt.NR;
    switch scheme
        case 'mrc',      NT = 1;
        case 'mrt',      NR = 1;
        case 'alamouti', NT = 2;
    end
    Rt = sqrtm(toeplitz(opt.corrTx .^ (0:NT-1)));
    Rr = sqrtm(toeplitz(opt.corrRx .^ (0:NR-1)));
    K  = 2e4;                                       % channel uses per chunk
    ber   = zeros(size(snrDb));
    nBits = zeros(size(snrDb));

    for i = 1:numel(snrDb)
        N0 = 10^(-snrDb(i)/10);
        nErr = 0;  nTot = 0;
        while nErr < opt.minErr && nTot < opt.maxBits
            switch scheme
                case 'mrc'
                    b = randi([0 1], 2*K, 1);  s = qam_mapper(b, 4).';
                    H = Rr * crandn(NR, K);
                    y = H .* s + sqrt(N0) * crandn(NR, K);
                    z = sum(conj(H) .* y, 1);                    % h^H y
                case 'mrt'
                    b = randi([0 1], 2*K, 1);  s = qam_mapper(b, 4).';
                    H  = Rt * crandn(NT, K);                     % column k = channel h (NT x 1)
                    HT = opt.csiRho * H + sqrt(1 - opt.csiRho^2) * crandn(NT, K);
                    if opt.cbBits == 0
                        W = conj(HT) ./ vecnorm(HT, 2, 1);       % w = h* / ||h||
                    else
                        ph  = 2*pi*(0:2^opt.cbBits-1)/2^opt.cbBits;
                        gc  = abs(HT(1, :).' + HT(2, :).' .* exp(1j*ph));  % |h^T w| for each code word
                        [~, best] = max(gc, [], 2);
                        W = [ones(1, K); exp(1j*ph(best))] / sqrt(2);
                    end
                    g = sum(H .* W, 1);                          % effective channel h^T w
                    y = g .* s + sqrt(N0) * crandn(1, K);
                    z = conj(g) .* y;                            % Rx knows g (from DMRS)
                case 'alamouti'
                    b = randi([0 1], 4*K, 1);  s = qam_mapper(b, 4);
                    X = alamouti_encode(s);                      % 2 x 2K
                    Kp = K;                                      % symbol pairs
                    H = zeros(NR, 2, Kp);
                    for p = 1:Kp, H(:, :, p) = Rr * crandn(NR, 2) * Rt; end
                    s1h = zeros(1, Kp);  s2h = s1h;
                    for r = 1:NR
                        h1 = squeeze(H(r, 1, :)).';  h2 = squeeze(H(r, 2, :)).';
                        y1 = h1 .* X(1, 1:2:end) + h2 .* X(2, 1:2:end) + sqrt(N0) * crandn(1, Kp);
                        y2 = h1 .* X(1, 2:2:end) + h2 .* X(2, 2:2:end) + sqrt(N0) * crandn(1, Kp);
                        [a1, a2] = alamouti_combine(y1, y2, h1, h2);
                        s1h = s1h + a1;  s2h = s2h + a2;
                    end
                    z = reshape([s1h; s2h], 1, []);
                case {'zf_rx', 'mmse_rx', 'zf_tx'}
                    b = randi([0 1], 2*NT*K, 1);
                    s = reshape(qam_mapper(b, 4), NT, 1, K);
                    H = pagemtimes(pagemtimes(Rr, crandn3(NR, NT, K)), Rt);
                    n = sqrt(N0) * crandn3(NR, 1, K);
                    switch scheme
                        case 'zf_rx'
                            y = pagemtimes(H, s) + n;
                            G = pagemtimes(H, 'ctranspose', H, 'none');           % H^H H
                            z = pagemldivide(G, pagemtimes(H, 'ctranspose', y, 'none'));
                        case 'mmse_rx'
                            y = pagemtimes(H, s) + n;
                            G = pagemtimes(H, 'ctranspose', H, 'none') + N0 * eye(NT);
                            z = pagemldivide(G, pagemtimes(H, 'ctranspose', y, 'none'));
                        case 'zf_tx'
                            HT = opt.csiRho * H + sqrt(1 - opt.csiRho^2) * crandn3(NR, NT, K);
                            P  = pageinv(HT);                                     % H^-1 (NT x NR)
                            beta = sqrt(NT ./ sum(abs(P).^2, [1 2]));             % total power NT
                            x  = beta .* pagemtimes(P, s);
                            y  = pagemtimes(H, x) + n;
                            z  = y ./ beta;                                       % Rx removes the common gain
                    end
                    z = reshape(z, 1, []);
            end
            bh = qpsk_demod(z);
            nErr = nErr + sum(bh ~= b);
            nTot = nTot + numel(b);
        end
        ber(i)   = nErr / nTot;
        nBits(i) = nTot;
        if nErr < 20, ber(i) = NaN; end                  % too few errors to trust
    end
end

function z = crandn(m, n)
% Complex Gaussian CN(0, 1) matrix.
    z = (randn(m, n) + 1j*randn(m, n)) / sqrt(2);
end

function z = crandn3(m, n, p)
% Complex Gaussian CN(0, 1) array of size m x n x p.
    z = (randn(m, n, p) + 1j*randn(m, n, p)) / sqrt(2);
end
