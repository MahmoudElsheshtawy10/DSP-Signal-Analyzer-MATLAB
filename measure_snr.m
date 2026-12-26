function snr_db = measure_snr(signal, noise)
% MEASURE_SNR Computes SNR in dB = 10 * log10(P_signal / P_noise).
    signal = signal(:);
    noise  = noise(:);
    P_signal = mean(signal .^ 2);
    P_noise  = mean(noise .^ 2);
    if P_noise <= 1e-18
        snr_db = 99.9;
    elseif P_signal <= 1e-18
        snr_db = -99.9;
    else
        snr_db = 10 * log10(P_signal / P_noise);
    end
end
