function [x, Fs, fileName] = load_signal()
% LOAD_SIGNAL Loads a sound file (audioread) or CSV/TXT (readmatrix).
    while true
        fileName = input('Enter signal file path (e.g., mixed_sounds.wav or ecg_test.csv): ', 's');
        fileName = strtrim(fileName);
        if ~isfile(fileName)
            fprintf('File "%s" not found. Please try again.\n', fileName);
            continue;
        end

        [~, ~, ext] = fileparts(fileName);
        ext = lower(ext);

        if ismember(ext, {'.wav', '.mp3', '.flac', '.ogg', '.m4a'})
            [data, Fs] = audioread(fileName);
            if size(data, 2) > 1
                x = mean(data, 2); % Convert stereo to mono
            else
                x = data(:);
            end
            fprintf('Loaded audio "%s": %d samples at Fs = %d Hz.\n', fileName, length(x), Fs);
            break;
        elseif ismember(ext, {'.csv', '.txt'})
            data = readmatrix(fileName);
            data = data(~isnan(data(:, end)), end); % Take numeric column
            x = double(data(:));
            Fs = input('Enter sampling frequency Fs (Hz) for this CSV/TXT file: ');
            fprintf('Loaded text signal "%s": %d samples at Fs = %.1f Hz.\n', fileName, length(x), Fs);
            break;
        else
            fprintf('Unsupported extension "%s". Use WAV/MP3/CSV/TXT.\n', ext);
        end
    end
end
