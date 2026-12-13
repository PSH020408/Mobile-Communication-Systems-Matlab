function bits = qpsk_demod(z)
%QPSK_DEMOD  Hard-decision Gray QPSK demodulator (inverse of qam_mapper(., 4)).
%
%   bits = qpsk_demod(z)
%
%   qam_mapper (Part 1) maps bit 0 -> +1 and bit 1 -> -1 on each axis:
%   first bit on I, second bit on Q. A positive real gain on z does not
%   change the decision, so z may be any combiner output whose useful part
%   is (positive real) * s.
%
%   Output: column vector [b0; b1; b0; b1; ...]
%
%   Author : PARK, SEHO

    z = z(:).';
    bits = [real(z) < 0; imag(z) < 0];
    bits = double(bits(:));
end
