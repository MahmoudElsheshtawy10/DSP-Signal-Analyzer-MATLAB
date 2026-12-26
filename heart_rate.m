function [bpm, rIdx, y_smooth] = heart_rate(x, Fs)
% HEART_RATE Reads an ECG signal, detects R peaks, and prints resting range info.
    x = x(:);
    win = max(3, round(0.025 * Fs));
    y_smooth = moving_average(x, win);

    centered = y_smooth - mean(y_smooth);
    threshold = 0.45 * max(centered);
    minDist = max(1, round(0.32 * Fs));

    [~, rIdx] = manual_find_peaks(centered, threshold, minDist);

    if length(rIdx) < 2
        bpm = 0;
        fprintf('\nHeart Rate: Could not detect at least 2 R-peaks.\n');
    else
        rr_intervals = diff(rIdx) / Fs;
        mean_rr = mean(rr_intervals);
        bpm = 60 / mean_rr;

        fprintf('\n--- ECG Medical Summary ---\n');
        fprintf('Detected R-peaks: %d | Mean R-R interval: %.3f s\n', length(rIdx), mean_rr);
        fprintf('Measured Heart Rate: %.1f bpm\n', bpm);
        if bpm < 60
            fprintf('Interpretation: Below 60 bpm is slow (bradycardia).\n');
        elseif bpm <= 100
            fprintf('Interpretation: 60-100 bpm is normal.\n');
        else
            fprintf('Interpretation: Above 100 bpm is fast (tachycardia).\n');
        end
    end
    fprintf('For learning only. This is not a medical diagnosis.\n');
end
