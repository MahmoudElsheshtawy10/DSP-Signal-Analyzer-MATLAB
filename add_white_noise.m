function [noisy, noise] = add_white_noise(x, targetSnrDb)
% ADD_WHITE_NOISE Bonus function: mixes white noise at a target SNR (dB).
    x = x(:);
    rawNoise = randn(size(x));
    P_sig = mean(x .^ 2);
    P_raw = mean(rawNoise .^ 2);
    desiredNoisePower = P_sig / (10 ^ (targetSnrDb / 10));
    scale = sqrt(desiredNoisePower / max(P_raw, 1e-18));
    noise = rawNoise * scale;
    noisy = x + noise;
end
