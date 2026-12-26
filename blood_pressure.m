function [systolic, diastolic, pIdx, tIdx, y_smooth] = blood_pressure(x, Fs)
% BLOOD_PRESSURE Estimates systolic (mean peaks) & diastolic (mean troughs) in mmHg.
    x = x(:);
    win = max(3, round(0.06 * Fs));
    y_smooth = moving_average(x, win);

    midLevel = (max(y_smooth) + min(y_smooth)) / 2;
    minDist = max(1, round(0.4 * Fs));

    [peakVals, pIdx]   = manual_find_peaks(y_smooth, midLevel, minDist);
    [negTroughs, tIdx] = manual_find_peaks(-y_smooth, -midLevel, minDist);
    troughVals = -negTroughs;

    if isempty(peakVals)
        systolic = max(y_smooth);
    else
        systolic = mean(peakVals);
    end
    if isempty(troughVals)
        diastolic = min(y_smooth);
    else
        diastolic = mean(troughVals);
    end

    fprintf('\n--- Blood Pressure Summary ---\n');
    fprintf('Systolic (mean of peaks): %.1f mmHg | Diastolic (mean of troughs): %.1f mmHg\n', ...
        systolic, diastolic);
    fprintf('Reading: %.0f / %.0f mmHg\n', systolic, diastolic);

    if systolic < 120 && diastolic < 80
        fprintf('Interpretation: Below 120 / 80 is normal.\n');
    elseif systolic >= 120 && systolic <= 129 && diastolic < 80
        fprintf('Interpretation: 120-129 / below 80 is elevated.\n');
    else
        fprintf('Interpretation: 130 / 80 or more is high.\n');
    end
    fprintf('For learning only. This is not a medical diagnosis.\n');
end
