function save_result(y, Fs)
% SAVE_RESULT Saves any signal using audiowrite or writematrix.
    outName = input('Enter output filename (e.g., output.wav or output.csv): ', 's');
    outName = strtrim(outName);
    [~, ~, ext] = fileparts(outName);

    if strcmpi(ext, '.wav') || strcmpi(ext, '.flac')
        yNorm = y(:);
        maxA = max(abs(yNorm));
        if maxA > 1
            yNorm = 0.95 * yNorm / maxA;
        end
        audiowrite(outName, yNorm, round(Fs));
        fprintf('Saved audio file to "%s".\n', outName);
    else
        if isempty(ext)
            outName = [outName '.csv'];
        end
        writematrix(y(:), outName);
        fprintf('Saved matrix CSV/TXT file to "%s".\n', outName);
    end
end
