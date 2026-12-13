function [infoHat, z, nv] = nr_slot_rx(Y, H, cfg, tx, N0)
%NR_SLOT_RX  MIMO detection, soft demapping and decoding of one slot.
%
%   [infoHat, z, nv] = nr_slot_rx(Y, H, cfg, tx, N0)
%
%   Y  : Nsc-by-NR-by-14 received grid,  H : Nsc-by-NR-by-NT-by-14 channel
%   tx : transmitter struct (mode, M, K, perm are used; data are not)
%   N0 : noise variance per RE
%
%   Detection per resource element (Part 5 / Homework 3):
%     siso : MRC over NR antennas, z = h^H y / ||h||^2, nv = N0 / ||h||^2
%     txd  : SFBC (Alamouti on subcarrier pairs), channel = mean of the pair,
%            z = sqrt(2) (combiner output) / G, nv = 2 N0 / G, G = sum |h|^2
%     sm   : linear MMSE, W = (He^H He + N0 I)^-1 He^H, He = H / sqrt(2);
%            unbiased output z_k / mu_k with mu_k = [W He]_kk,
%            post-MMSE SINR = mu_k / (1 - mu_k)  ->  nv_k = (1 - mu_k)/mu_k
%   Then max-log LLRs (qam_llr), de-interleaving and soft Viterbi decoding.
%
%   Author : PARK, SEHO

    Yd = Y(:, :, cfg.dataSym);                 % Nsc x NR x nD
    Hd = H(:, :, :, cfg.dataSym);              % Nsc x NR x NT x nD
    [Nsc, NR, nD] = size(Yd);
    switch tx.mode
        case 'siso'
            h  = squeeze(Hd(:, :, 1, :));      % Nsc x NR x nD (NR = 1 squeezes)
            h  = reshape(h, Nsc, NR, nD);
            G  = squeeze(sum(abs(h).^2, 2));
            z  = squeeze(sum(conj(h) .* Yd, 2)) ./ G;
            nv = N0 ./ G;
            z = z(:);  nv = nv(:);
        case 'txd'
            o = 1:2:Nsc;  e = 2:2:Nsc;
            h1 = (Hd(o, :, 1, :) + Hd(e, :, 1, :)) / 2;   % (Nsc/2) x NR x 1 x nD
            h2 = (Hd(o, :, 2, :) + Hd(e, :, 2, :)) / 2;
            h1 = reshape(h1, Nsc/2, NR, nD);  h2 = reshape(h2, Nsc/2, NR, nD);
            y1 = Yd(o, :, :);  y2 = Yd(e, :, :);
            [a1, a2] = alamouti_combine(y1, y2, h1, h2);   % per Rx antenna
            G  = sum(abs(h1).^2 + abs(h2).^2, 2);
            z1 = sqrt(2) * sum(a1, 2) ./ G;
            z2 = sqrt(2) * sum(a2, 2) ./ G;
            zz = [reshape(z1, 1, []); reshape(z2, 1, [])];  % pair order (s1, s2)
            z  = zz(:);
            nvv = 2*N0 ./ G;
            nv = reshape([reshape(nvv, 1, []); reshape(nvv, 1, [])], [], 1);
            % reorder: pairs run along subcarriers inside each symbol
            z  = reorder_pairs(z,  Nsc, nD);
            nv = reorder_pairs(nv, Nsc, nD);
        case 'sm'
            nRE = Nsc * nD;
            He = permute(reshape(permute(Hd, [2 3 1 4]), NR, 2, nRE), [1 2 3]) / sqrt(2);
            yv = reshape(permute(Yd, [2 1 3]), NR, 1, nRE);
            A  = pagemtimes(He, 'ctranspose', He, 'none') + N0 * eye(2);
            W  = pagemldivide(A, pagemtimes(He, 'ctranspose', eye(NR), 'none'));   % 2 x NR x nRE
            zv = pagemtimes(W, yv);                                                % 2 x 1 x nRE
            WH = pagemtimes(W, He);
            mu = real([squeeze(WH(1, 1, :)).'; squeeze(WH(2, 2, :)).']);           % 2 x nRE
            zz = reshape(zv, 2, nRE) ./ mu;
            z  = zz(:);
            nv = reshape((1 - mu) ./ mu, [], 1);
    end
    nv = max(nv, 1e-6);
    L  = qam_llr(z, tx.M, nv);
    Lc = zeros(size(L));
    Lc(tx.perm) = L;                                 % undo the interleaver
    Lc = max(min(Lc, 50), -50);
    dec = vitdec(Lc, cfg.trellis, cfg.tblen, 'term', 'unquant');
    infoHat = dec(1:tx.K);
end

function v = reorder_pairs(v, Nsc, nD)
% z was built as [pair1 of all symbols, pair2 of all symbols, ...] blocks
% per symbol; bring it into subcarrier-major order inside each symbol.
    v = reshape(v, 2, Nsc/2, nD);                 % (s1/s2) x pair x symbol
    v = reshape(v, Nsc, nD);
    v = v(:);
end
