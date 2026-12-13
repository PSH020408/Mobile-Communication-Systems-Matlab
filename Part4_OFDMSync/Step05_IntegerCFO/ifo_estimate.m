function [dHat, metric] = ifo_estimate(Y, Z, dRange)
%IFO_ESTIMATE  Integer CFO estimation by correlation with a known pilot (lecture p.27).
%
%   [dHat, metric] = ifo_estimate(Y, Z, dRange)
%
%   Input
%     Y      : N-by-1 received pilot symbol after the FFT
%     Z      : N-by-1 known pilot (frequency domain)
%     dRange : candidate integer offsets, e.g. -10:10
%
%   Output
%     dHat   : estimated integer offset (subcarriers)
%     metric : C(d) = | sum_k Y(k + d) Z*(k) |  for every candidate
%
%   An integer CFO d0 shifts the subcarriers: Y(k) = Z(k - d0) (+ common
%   phase). Shifting Y back by the right d lines it up with Z, and the
%   correlation peaks.
%
%   Author : PARK, SEHO

    metric = zeros(size(dRange));
    for i = 1:numel(dRange)
        Ys = circshift(Y, -dRange(i));               % Ys(k) = Y(k + d)
        metric(i) = abs(sum(Ys .* conj(Z)));
    end
    [~, i] = max(metric);
    dHat = dRange(i);
end
