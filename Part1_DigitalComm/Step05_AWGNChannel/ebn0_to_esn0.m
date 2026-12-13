function EsN0_dB = ebn0_to_esn0(EbN0_dB, M, Rc)
%EBN0_TO_ESN0  Convert Eb/N0 to Es/N0 (both in dB).
%
%   EsN0_dB = ebn0_to_esn0(EbN0_dB, M, Rc)
%
%   Input
%     EbN0_dB : energy per INFORMATION bit over N0 [dB] (scalar or vector)
%     M       : modulation order (bits per symbol = log2(M))
%     Rc      : code rate k/n (use 1 for uncoded)
%
%   Relation
%     One symbol carries log2(M) coded bits = log2(M)*Rc information bits,
%     so  Es = log2(M) * Rc * Eb  and
%         Es/N0 [dB] = Eb/N0 [dB] + 10*log10(log2(M) * Rc)
%
%   Author : PARK, SEHO

    EsN0_dB = EbN0_dB + 10*log10(log2(M) * Rc);
end
