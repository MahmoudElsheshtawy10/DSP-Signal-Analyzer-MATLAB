function y = fft_filter_mask(x, Fs, cutoffHz, mode)
% FFT_FILTER_MASK Keeps only low or high frequencies via symmetric FFT mask + ifft.
    x = x(:);
    L = length(x);
    X = fft(x);
    f_full = (0:L-1)' * (Fs / L);
    f_sym = min(f_full, Fs - f_full);

    if strcmpi(mode, 'lowpass')
        mask = (f_sym <= cutoffHz);
    elseif strcmpi(mode, 'highpass')
        mask = (f_sym > cutoffHz);
    else
        error('Mode must be ''lowpass'' or ''highpass''.');
    end

    Y = X .* mask;
    y = real(ifft(Y));
end
