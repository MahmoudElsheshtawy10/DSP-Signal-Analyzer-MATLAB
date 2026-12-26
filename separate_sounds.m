function [lowSound, highSound] = separate_sounds(x, Fs, cutoffHz)
% SEPARATE_SOUNDS Splits a mixed signal into low and high frequency sounds.
    lowSound  = fft_filter_mask(x, Fs, cutoffHz, 'lowpass');
    highSound = fft_filter_mask(x, Fs, cutoffHz, 'highpass');
end
