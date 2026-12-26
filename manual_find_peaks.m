function [peakVals, peakIdx] = manual_find_peaks(y, minHeight, minDistance)
% MANUAL_FIND_PEAKS Finds local maxima by hand without using findpeaks.
    y = y(:);
    N = length(y);
    candIdx = [];
    candVals = [];

    for i = 2:N-1
        if y(i) > y(i-1) && y(i) >= y(i+1) && y(i) >= minHeight
            candIdx(end+1, 1) = i; %#ok<AGROW>
            candVals(end+1, 1) = y(i); %#ok<AGROW>
        end
    end

    if isempty(candIdx)
        peakVals = [];
        peakIdx = [];
        return;
    end

    % Sort descending by amplitude to enforce minDistance cleanly
    [~, order] = sort(candVals, 'descend');
    selected = [];
    for k = 1:length(order)
        idx = candIdx(order(k));
        if isempty(selected) || all(abs(selected - idx) >= minDistance)
            selected(end+1, 1) = idx; %#ok<AGROW>
        end
    end

    selected = sort(selected, 'ascend');
    peakIdx = selected;
    peakVals = y(selected);
end
