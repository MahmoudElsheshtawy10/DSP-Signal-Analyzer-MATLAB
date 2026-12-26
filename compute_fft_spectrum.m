function [f, P1] = compute_fft_spectrum(x, Fs)
% COMPUTE_FFT_SPECTRUM One-sided FFT amplitude spectrum |P1(f)|.
    x = x(:);
    L = length(x);
    Y = fft(x);
    P2 = abs(Y / L);
    halfLen = floor(L / 2) + 1;
    P1 = P2(1:halfLen);
    if L > 2
        if mod(L, 2) == 0
            P1(2:end-1) = 2 * P1(2:end-1);
        else
            P1(2:end) = 2 * P1(2:end);
        end
    end
    f = Fs * (0:floor(L / 2))' / L;
end
