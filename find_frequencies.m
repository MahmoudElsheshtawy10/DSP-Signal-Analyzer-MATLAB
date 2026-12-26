function [peakFreqs, peakAmps] = find_frequencies(x, Fs, numPeaks)
% FIND_FREQUENCIES Detects strongest frequency peaks of |P1(f)|.
    if nargin < 3
        numPeaks = 5;
    end
    [f, P1] = compute_fft_spectrum(x, Fs);
    df = Fs / length(x);
    minHeight = 0.08 * max(P1(2:end));
    minDistBins = max(1, round(2 / max(df, 1e-6)));

    [vals, idx] = manual_find_peaks(P1, minHeight, minDistBins);
    if isempty(vals)
        peakFreqs = [];
        peakAmps = [];
        return;
    end

    [valsSorted, ord] = sort(vals, 'descend');
    keepN = min(numPeaks, length(valsSorted));
    topIdx = idx(ord(1:keepN));
    peakFreqs = f(topIdx);
    peakAmps = valsSorted(1:keepN);
end
