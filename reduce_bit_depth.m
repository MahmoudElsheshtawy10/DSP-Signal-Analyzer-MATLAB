function [xq, err, snr_db, step] = reduce_bit_depth(x, N)
% REDUCE_BIT_DEPTH Uniform quantization with N bits: step = range / 2^N.
    x = x(:);
    N = max(1, min(16, round(N)));
    xMin = min(x);
    xMax = max(x);
    sigRange = max(xMax - xMin, 1e-12);
    levels = 2 ^ N;
    step = sigRange / levels;

    idx = floor((x - xMin) / step);
    idx = min(levels - 1, max(0, idx));
    xq = xMin + (idx + 0.5) * step;

    err = x - xq;
    snr_db = measure_snr(x, err);
end
