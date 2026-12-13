function G = subcarrier_gram(N, spacing, numSamples)
%SUBCARRIER_GRAM  Inner products of time-limited complex-exponential subcarriers.
%
%   G = subcarrier_gram(N, spacing)
%   G = subcarrier_gram(N, spacing, numSamples)
%
%   Input
%     N          : number of subcarriers
%     spacing    : subcarrier spacing in units of 1/T (1 = OFDM)
%     numSamples : (optional) integration grid per symbol, default 4096
%
%   Output
%     G          : N-by-N matrix, G(k,l) = 1/T int_0^T e^{j2pi f_k t} e^{-j2pi f_l t} dt
%                  with f_k = k * spacing / T
%
%   Lecture p.14: with f_k = k/T the subcarriers are orthogonal, G = I.
%   Any other spacing gives non-zero off-diagonal terms = inter-carrier
%   interference (ICI) coefficients.
%
%   Author : PARK, SEHO

    if nargin < 3, numSamples = 4096; end
    T  = 1;
    t  = (0:numSamples-1).' * T / numSamples;    % rectangle rule over one period
    fk = (0:N-1) * spacing / T;
    S  = exp(1j*2*pi*t*fk);                       % numSamples-by-N, one subcarrier per column
    G  = (S' * S).' / numSamples;                 % (1/T) * integral, G(k,l)
end
