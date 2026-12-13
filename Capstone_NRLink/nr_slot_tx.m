function tx = nr_slot_tx(cfg, mode, M, nid2)
%NR_SLOT_TX  Build one slot of the simplified NR downlink.
%
%   tx = nr_slot_tx(cfg, mode, M, nid2)
%
%   mode : 'siso' (1 Tx port), 'txd' (2 ports, SFBC / Alamouti, 1 layer),
%          'sm'   (2 ports, 2-layer spatial multiplexing)
%   M    : 4, 16 or 64 (QAM order)
%   nid2 : PSS sequence index 0, 1, 2
%
%   tx fields
%     x      : NT-by-(14*Ls) time-domain signal (unit power per used RE)
%     grid   : Nsc-by-14-by-NT resource grid
%     info   : transport-block bits, K-by-1
%     perm   : interleaver permutation of the coded bits
%     dmrs   : Nsc-by-14-by-NT DMRS values (0 where a port sends nothing)
%     NT, nLayers, K (TB size), M, mode
%
%   Steps: TB bits -> convolutional code (rate 1/2, zero tail) -> random
%   interleaver -> QAM (qam_mapper, Part 1) -> layer / SFBC mapping ->
%   resource grid with PSS + DMRS -> OFDM (IFFT x sqrt(N), CP).
%
%   Author : PARK, SEHO

    switch mode
        case 'siso', NT = 1; nL = 1;
        case 'txd',  NT = 2; nL = 1;
        case 'sm',   NT = 2; nL = 2;
        otherwise,   error('mode must be siso, txd or sm');
    end
    k   = log2(M);
    nRE = cfg.Nsc * numel(cfg.dataSym);               % data REs per layer
    Ncb = nRE * nL * k;                               % coded bits
    K   = Ncb/2 - 6;                                  % info bits (6 tail bits)

    % --- channel coding ---------------------------------------------------
    info  = randi([0 1], K, 1);
    coded = convenc([info; zeros(6, 1)], cfg.trellis);
    perm  = randperm(Ncb).';
    cb    = coded(perm);
    s     = qam_mapper(cb, M);                        % nRE*nL symbols

    % --- resource grid ----------------------------------------------------
    grid = zeros(cfg.Nsc, cfg.nSym, NT);
    switch mode
        case 'siso'
            grid(:, cfg.dataSym, 1) = reshape(s, cfg.Nsc, []);
        case 'txd'                                    % SFBC on subcarrier pairs (k, k+1)
            S = reshape(s, cfg.Nsc, []);
            for j = 1:numel(cfg.dataSym)
                X = alamouti_encode(S(:, j));         % 2 x Nsc, includes 1/sqrt(2)
                grid(:, cfg.dataSym(j), 1) = X(1, :).';
                grid(:, cfg.dataSym(j), 2) = X(2, :).';
            end
        case 'sm'                                     % layer l -> port l, power split
            S = reshape(s, 2, []);
            grid(:, cfg.dataSym, 1) = reshape(S(1, :), cfg.Nsc, []) / sqrt(2);
            grid(:, cfg.dataSym, 2) = reshape(S(2, :), cfg.Nsc, []) / sqrt(2);
    end

    % PSS (port 1 only)
    grid(cfg.pssSc, cfg.pssSym, 1) = mseq_pss(nid2);

    % DMRS: QPSK pseudo-random, port p on comb p (even / odd subcarriers)
    dmrs = zeros(cfg.Nsc, cfg.nSym, NT);
    rs = RandStream('mt19937ar', 'Seed', 2026);
    for p = 1:NT
        sc = (p:2:cfg.Nsc).';
        if NT == 1, sc = (1:2:cfg.Nsc).'; end
        for d = cfg.dmrsSym
            v = ((2*randi(rs, [0 1], numel(sc), 1) - 1) + 1j*(2*randi(rs, [0 1], numel(sc), 1) - 1)) / sqrt(2);
            dmrs(sc, d, p) = v;
        end
    end
    grid(:, cfg.dmrsSym, :) = dmrs(:, cfg.dmrsSym, :);

    % --- OFDM modulation -------------------------------------------------
    x = zeros(NT, cfg.nSym * cfg.Ls);
    for p = 1:NT
        for m = 1:cfg.nSym
            F = zeros(cfg.N, 1);
            F(cfg.bins) = grid(:, m, p);
            t = ifft(F) * sqrt(cfg.N);
            x(p, (m-1)*cfg.Ls + (1:cfg.Ls)) = [t(end-cfg.Ncp+1:end); t].';
        end
    end
    tx = struct('x', x, 'grid', grid, 'info', info, 'perm', perm, 'dmrs', dmrs, ...
                'NT', NT, 'nLayers', nL, 'K', K, 'M', M, 'mode', mode);
end
