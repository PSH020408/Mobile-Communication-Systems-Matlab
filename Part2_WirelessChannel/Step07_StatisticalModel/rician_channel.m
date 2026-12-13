function h = rician_channel(N, K)
%RICIAN_CHANNEL  Independent Rician (K > 0) or Rayleigh (K = 0) channel gains.
%
%   h = rician_channel(N, K)
%
%   Input
%     N : number of samples
%     K : Rician K-factor (linear) = LOS power / scattered power
%         K = 0 -> Rayleigh,  K = Inf -> no fading (AWGN)
%
%   Output
%     h : N-by-1 complex gains, E|h|^2 = 1
%
%   Model
%     h = sqrt(K/(K+1)) * e^{j phi0}  +  sqrt(1/(K+1)) * CN(0, 1)
%         (line-of-sight part)           (scattered part, Rayleigh)
%
%   Author : PARK, SEHO

    if isinf(K)
        h = ones(N, 1);
        return
    end
    los  = sqrt(K/(K+1));                            % LOS phase fixed to 0
    scat = sqrt(1/(K+1)) * (randn(N, 1) + 1j*randn(N, 1)) / sqrt(2);
    h    = los + scat;
end
