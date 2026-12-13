function bits = info_source(numBits, seed)
%INFO_SOURCE  Generate an i.i.d. equiprobable binary sequence.
%
%   bits = info_source(numBits)        random bits (current RNG state)
%   bits = info_source(numBits, seed)  reproducible bits from a fixed seed
%
%   Input
%     numBits : number of bits to generate (positive integer)
%     seed    : (optional) random number generator seed
%
%   Output
%     bits    : numBits-by-1 column vector of 0s and 1s
%
%   Model
%     Ideal source coder output: each bit is independent and
%     P(b = 0) = P(b = 1) = 1/2.
%
%   Author : PARK, SEHO

    % nargin = number of input arguments actually given by the caller
    if nargin >= 2
        rng(seed);          % fix the random generator -> same bits every run
    end

    % randi([0 1], rows, cols) draws integers uniformly from {0, 1}
    bits = randi([0 1], numBits, 1);
end
