function [s1h, s2h] = alamouti_combine(y1, y2, h1, h2)
%ALAMOUTI_COMBINE  Alamouti combining for one receive antenna.
%
%   [s1h, s2h] = alamouti_combine(y1, y2, h1, h2)
%
%   Input
%     y1, y2 : received samples in slots t1 and t2
%     h1, h2 : channel from antenna 1 and 2 (constant over the two slots)
%
%   Output (lecture p.20)
%     s1h = h1* y1 + h2 y2*  = (|h1|^2 + |h2|^2) s1 / sqrt(2) + noise
%     s2h = h2* y1 - h1 y2*  = (|h1|^2 + |h2|^2) s2 / sqrt(2) + noise
%   The two symbols separate perfectly (orthogonal code) and each sees the
%   sum of both channel powers -> diversity order 2 without CSI at the Tx.
%
%   Author : PARK, SEHO

    s1h = conj(h1).*y1 + h2.*conj(y2);
    s2h = conj(h2).*y1 - h1.*conj(y2);
end
