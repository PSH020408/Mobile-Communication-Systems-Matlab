function [ser, nSym] = ser_sim(M, EsN0_dB, mode, opt)
%SER_SIM  Monte Carlo symbol error rate of M-QAM over AWGN or Rayleigh fading.
%
%   ser = ser_sim(M, EsN0_dB, mode)
%   ser = ser_sim(M, EsN0_dB, mode, opt)
%
%   mode
%     'awgn'         y = x + n
%     'rayleigh_raw' y = h x + n, detection directly on y (no channel knowledge)
%     'rayleigh_eq'  r = y / h  (zero-forcing with the true h), then detection
%     'rayleigh_est' r = y / h_hat, h_hat from Np pilot symbols (opt.Np)
%
%   opt (optional struct)
%     minErr  : stop after this many symbol errors   (default 500)
%     maxSym  : stop after this many symbols         (default 2e6)
%     Np      : number of pilots for 'rayleigh_est'  (default 1, Inf = no noise)
%     rho     : correlation between the channel at the pilot and at the
%               data symbol for 'rayleigh_est' (default 1). With Doppler
%               fd and pilot age tau: rho = J0(2 pi fd tau) (Jakes).
%
%   Model (homework 1, problem 3)
%     h = hR + j hI,  n = nR + j nI with hR, hI, nR, nI ~ N(0, 1/2)
%     -> E|h|^2 = 1. Signal power Es = 1, noise variance N0 = 10^(-EsN0/10).
%     Pilot estimate: Np known pilots p = 1 with the same h (block fading):
%       h_hat = mean(y_p) = h + e,  e ~ CN(0, N0 / Np)
%     Outdated pilot (time-varying channel): the pilot saw h_p, where
%       h_p = rho h + sqrt(1 - rho^2) w,  w ~ CN(0, 1)
%
%   Author : PARK, SEHO

    if nargin < 4, opt = struct(); end
    if ~isfield(opt, 'minErr'), opt.minErr = 500; end
    if ~isfield(opt, 'maxSym'), opt.maxSym = 2e6; end
    if ~isfield(opt, 'Np'),     opt.Np     = 1;   end
    if ~isfield(opt, 'rho'),    opt.rho    = 1;   end
    chunk = 1e5;
    k = log2(M);
    ser  = zeros(size(EsN0_dB));
    nSym = zeros(size(EsN0_dB));
    for i = 1:numel(EsN0_dB)
        N0 = 10^(-EsN0_dB(i)/10);
        nErr = 0;  nTot = 0;
        while nErr < opt.minErr && nTot < opt.maxSym
            bits = randi([0 1], k*chunk, 1);
            x = qam_mapper(bits, M);
            [idxTx] = qam_slicer(x, M);                         % true labels
            n = sqrt(N0/2) * (randn(chunk, 1) + 1j*randn(chunk, 1));
            switch mode
                case 'awgn'
                    r = x + n;
                otherwise
                    h = (randn(chunk, 1) + 1j*randn(chunk, 1)) / sqrt(2);
                    y = h .* x + n;
                    switch mode
                        case 'rayleigh_raw'
                            r = y;
                        case 'rayleigh_eq'
                            r = y ./ h;
                        case 'rayleigh_est'
                            w  = (randn(chunk, 1) + 1j*randn(chunk, 1)) / sqrt(2);
                            hp = opt.rho * h + sqrt(1 - opt.rho^2) * w;   % channel seen by the pilot
                            e  = sqrt(N0/(2*opt.Np)) * (randn(chunk, 1) + 1j*randn(chunk, 1));
                            r  = y ./ (hp + e);
                        otherwise
                            error('unknown mode');
                    end
            end
            idxRx = qam_slicer(r, M);
            nErr = nErr + sum(idxRx ~= idxTx);
            nTot = nTot + chunk;
        end
        ser(i)  = nErr / nTot;
        nSym(i) = nTot;
    end
end
