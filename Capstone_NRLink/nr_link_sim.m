function res = nr_link_sim(cfg, sim)
%NR_LINK_SIM  End-to-end simulation of the simplified NR downlink.
%
%   res = nr_link_sim(cfg, sim)
%
%   sim fields (defaults in brackets)
%     mode        'siso' | 'txd' | 'sm'                  ['txd']
%     M           QAM order                              [4]
%     NR          receive antennas                       [2]
%     profile     TDL profile                            ['TDLC300']
%     speed       km/h                                   [30]
%     snrDb       SNR per RE per Rx antenna (vector)     [0:5:20]
%     nSlots      slots per SNR point                    [100]
%     perfectSync true: genie timing and CFO             [false]
%     perfectCsi  true: true channel instead of DMRS     [false]
%     cfoMax      CFO uniform in [-cfoMax, cfoMax] Hz    [2000]
%     leadMax     unknown start: uniform 20 .. leadMax   [300]
%
%   res fields (per SNR point)
%     bler, ber, thr (Mbit/s), se (bit/s/Hz over 24 PRB), syncFail,
%     timingErr (mean |error| in samples), cfoErr (rms, Hz), K (TB size)
%
%   Per slot: random cell ID (PSS index), start time, CFO and channel ->
%   nr_slot_tx -> tdl_mimo_channel -> nr_sync -> CFO correction ->
%   nr_ofdm_demod -> nr_chest -> nr_slot_rx -> compare TB bits.
%
%   Author : PARK, SEHO

    d = struct('mode', 'txd', 'M', 4, 'NR', 2, 'profile', 'TDLC300', 'speed', 30, ...
               'snrDb', 0:5:20, 'nSlots', 100, 'perfectSync', false, ...
               'perfectCsi', false, 'cfoMax', 2000, 'leadMax', 300);
    f = fieldnames(d);
    for i = 1:numel(f)
        if ~isfield(sim, f{i}), sim.(f{i}) = d.(f{i}); end
    end
    nP = numel(sim.snrDb);
    res = struct('bler', zeros(1, nP), 'ber', zeros(1, nP), 'thr', zeros(1, nP), ...
                 'se', zeros(1, nP), 'syncFail', zeros(1, nP), 'timingErr', zeros(1, nP), ...
                 'cfoErr', zeros(1, nP), 'K', 0);
    for i = 1:nP
        N0 = 10^(-sim.snrDb(i)/10);
        nBlkErr = 0;  nBitErr = 0;  nBits = 0;  nFail = 0;  tErr = 0;  cErr = 0;
        for s = 1:sim.nSlots
            nid2 = randi([0 2]);
            tx = nr_slot_tx(cfg, sim.mode, sim.M, nid2);
            ch = struct('profile', sim.profile, 'speed', sim.speed, 'NR', sim.NR, ...
                        'lead', randi([20 sim.leadMax]), 'cfo', sim.cfoMax*(2*rand - 1), 'N0', N0);
            [y, Ht] = tdl_mimo_channel(tx.x, cfg, ch);
            n  = 0:size(y, 2) - 1;
            tTrue = ch.lead + cfg.Ncp + 1;                       % true FFT start of symbol 1
            if sim.perfectSync
                y = y .* exp(-1j*2*pi*ch.cfo*n/cfg.fs);
                start1 = tTrue;
            else
                [nHat, idHat, cfoHat] = nr_sync(y, cfg, sim.leadMax + cfg.Ncp + 50);
                if idHat ~= nid2 || abs(nHat - tTrue) > cfg.Ncp/2, nFail = nFail + 1; end
                tErr = tErr + abs(nHat - tTrue);
                cErr = cErr + (cfoHat - ch.cfo)^2;
                y = y .* exp(-1j*2*pi*cfoHat*n/cfg.fs);
                start1 = max(nHat - cfg.backoff, 1);
            end
            if start1 + (cfg.nSym - 1)*cfg.Ls + cfg.N - 1 > size(y, 2)
                % sync locked far outside the slot (very low SNR): the slot is lost
                nBlkErr = nBlkErr + 1;  nBitErr = nBitErr + tx.K/2;  nBits = nBits + tx.K;
                continue;
            end
            Y = nr_ofdm_demod(y, cfg, start1);
            if sim.perfectCsi
                dlt = start1 - tTrue;                             % window shift -> phase ramp
                H = Ht .* exp(1j*2*pi*cfg.kIdx*dlt/cfg.N);
            else
                H = nr_chest(Y, tx.dmrs, cfg);
            end
            bh = nr_slot_rx(Y, H, cfg, tx, N0);
            e  = sum(bh ~= tx.info);
            nBitErr = nBitErr + e;  nBits = nBits + tx.K;
            nBlkErr = nBlkErr + (e > 0);
        end
        res.bler(i) = nBlkErr / sim.nSlots;
        res.ber(i)  = nBitErr / nBits;
        res.thr(i)  = (1 - res.bler(i)) * tx.K / cfg.slot / 1e6;
        res.se(i)   = (1 - res.bler(i)) * tx.K / cfg.slot / (cfg.Nsc * cfg.scs);
        res.syncFail(i)  = nFail / sim.nSlots;
        res.timingErr(i) = tErr / sim.nSlots;
        res.cfoErr(i)    = sqrt(cErr / sim.nSlots);
        res.K = tx.K;
    end
end
