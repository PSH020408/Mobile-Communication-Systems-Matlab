function X = alamouti_encode(s)
%ALAMOUTI_ENCODE  2x1 Alamouti space-time block code.
%
%   X = alamouti_encode(s)
%
%   Input
%     s : column of symbols (even length), taken in pairs (s1, s2)
%
%   Output
%     X : 2-by-numel(s) transmit matrix, row = antenna, column = time slot
%           slot t1: antenna 1 sends  s1,   antenna 2 sends  s2
%           slot t2: antenna 1 sends -s2*,  antenna 2 sends  s1*
%         Each antenna carries half of the total power (factor 1/sqrt(2)).
%
%   Lecture p.20: diversity without channel knowledge at the transmitter.
%
%   Author : PARK, SEHO

    s1 = s(1:2:end).';  s2 = s(2:2:end).';
    X  = zeros(2, numel(s));
    X(:, 1:2:end) = [s1; s2];
    X(:, 2:2:end) = [-conj(s2); conj(s1)];
    X  = X / sqrt(2);
end
