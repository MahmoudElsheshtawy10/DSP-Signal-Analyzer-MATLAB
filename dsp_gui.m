function dsp_gui()
% DSP_GUI Bonus graphical interface using uifigure (MATLAB R2018a+).
% Calls the exact same hand-written algorithm files in this folder.
    fig = uifigure('Name', 'DSP Goal-Oriented Analyzer (GUI Bonus)', ...
        'Position', [120 120 960 600]);

    % State
    S.x = [];
    S.y = [];
    S.Fs = 8000;

    % Controls Panel
    uilabel(fig, 'Position', [20 555 200 22], 'Text', '1. Load Signal File:', 'FontWeight', 'bold');
    btnLoad = uibutton(fig, 'Position', [20 520 220 30], 'Text', 'Browse WAV / CSV / TXT...');
    lblInfo = uilabel(fig, 'Position', [20 492 240 22], 'Text', 'No signal loaded.');

    uilabel(fig, 'Position', [20 455 200 22], 'Text', '2. Choose Goal:', 'FontWeight', 'bold');
    goalList = { ...
        'Show the signal', ...
        'Find the frequencies inside', ...
        'Remove noise (Moving Avg)', ...
        'Remove noise (FFT Low-Pass)', ...
        'Separate two mixed sounds', ...
        'Keep only low sounds', ...
        'Keep only high sounds', ...
        'Reduce bit depth (N bits)', ...
        'Add an echo', ...
        'Read heart signal (ECG)', ...
        'Read brain signal (EEG)', ...
        'Read blood pressure signal', ...
        'Bonus: Mix White Noise (10 dB)'};
    ddGoal = uidropdown(fig, 'Position', [20 422 220 28], 'Items', goalList);

    uilabel(fig, 'Position', [20 385 220 22], 'Text', 'Parameter (Cutoff Hz / Bits / L):');
    edtParam = uieditfield(fig, 'numeric', 'Position', [20 355 220 26], 'Value', 800);

    btnRun  = uibutton(fig, 'Position', [20 310 220 34], 'Text', 'Run Goal', 'FontWeight', 'bold');
    btnPlay = uibutton(fig, 'Position', [20 268 105 28], 'Text', 'Play Result');
    btnSave = uibutton(fig, 'Position', [135 268 105 28], 'Text', 'Save Result');

    txtOut = uitextarea(fig, 'Position', [20 25 220 228], 'Editable', 'off', ...
        'Value', {'Results & medical explanation will appear here.'});

    % 2x2 Axes
    ax1 = uiaxes(fig, 'Position', [270 310 325 260]); title(ax1, 'Original (Time)');
    ax2 = uiaxes(fig, 'Position', [615 310 325 260]); title(ax2, 'Original (FFT)');
    ax3 = uiaxes(fig, 'Position', [270 25  325 260]); title(ax3, 'Result (Time)');
    ax4 = uiaxes(fig, 'Position', [615 25  325 260]); title(ax4, 'Result (FFT)');

    btnLoad.ButtonPushedFcn = @onLoad;
    btnRun.ButtonPushedFcn  = @onRun;
    btnPlay.ButtonPushedFcn = @(~,~) playIfValid();
    btnSave.ButtonPushedFcn = @onSave;

    function onLoad(~, ~)
        [fName, fPath] = uigetfile({'*.wav;*.mp3;*.csv;*.txt', 'Signal Files'});
        if isequal(fName, 0), return; end
        fullP = fullfile(fPath, fName);
        [~, ~, ext] = fileparts(fullP);
        if ismember(lower(ext), {'.wav', '.mp3'})
            [data, fs] = audioread(fullP);
            S.x = mean(data, 2);
            S.Fs = fs;
        else
            data = readmatrix(fullP);
            S.x = double(data(~isnan(data(:, end)), end));
            ansFs = inputdlg('Enter Sampling Frequency Fs (Hz):', 'Fs', 1, {'250'});
            if isempty(ansFs), return; end
            S.Fs = str2double(ansFs{1});
        end
        S.y = S.x;
        lblInfo.Text = sprintf('%s (%d pts, %.0f Hz)', fName, length(S.x), S.Fs);
        updatePlots();
    end

    function onRun(~, ~)
        if isempty(S.x), uialert(fig, 'Load a signal first.', 'No Signal'); return; end
        p = edtParam.Value;
        g = ddGoal.Value;
        S.y = S.x;
        msg = {};

        switch g
            case 'Show the signal'
                msg = {sprintf('Samples: %d, Fs: %.1f Hz', length(S.x), S.Fs)};
            case 'Find the frequencies inside'
                [pf, pa] = find_frequencies(S.x, S.Fs, 5);
                msg = arrayfun(@(f,a) sprintf('%.2f Hz (|P1|=%.4f)', f, a), pf, pa, 'UniformOutput', false);
            case 'Remove noise (Moving Avg)'
                S.y = moving_average(S.x, max(3, round(p)));
                msg = {sprintf('Moving Avg L=%d', max(3, round(p)))};
            case 'Remove noise (FFT Low-Pass)'
                S.y = fft_filter_mask(S.x, S.Fs, p, 'lowpass');
                msg = {sprintf('FFT Low-Pass fc=%.1f Hz', p)};
            case 'Separate two mixed sounds'
                [S.y, ~] = separate_sounds(S.x, S.Fs, p);
                msg = {sprintf('Low sound <= %.1f Hz shown', p)};
            case 'Keep only low sounds'
                S.y = fft_filter_mask(S.x, S.Fs, p, 'lowpass');
                msg = {sprintf('Kept <= %.1f Hz', p)};
            case 'Keep only high sounds'
                S.y = fft_filter_mask(S.x, S.Fs, p, 'highpass');
                msg = {sprintf('Kept > %.1f Hz', p)};
            case 'Reduce bit depth (N bits)'
                bits = max(1, min(16, round(p)));
                [S.y, ~, snrQ, step] = reduce_bit_depth(S.x, bits);
                msg = {sprintf('%d bits | step=%.5f | SNR=%.2f dB', bits, step, snrQ)};
            case 'Add an echo'
                S.y = add_echo(S.x, S.Fs, 0.25, 0.5);
                msg = {'Added echo (0.25 s, gain=0.5)'};
            case 'Read heart signal (ECG)'
                [bpm, ~, S.y] = heart_rate(S.x, S.Fs);
                msg = {sprintf('Heart Rate: %.1f bpm', bpm), 'For learning only. This is not a medical diagnosis.'};
            case 'Read brain signal (EEG)'
                [band, ~, S.y] = eeg_analysis(S.x, S.Fs);
                msg = {['Strongest Band: ' band], 'For learning only. This is not a medical diagnosis.'};
            case 'Read blood pressure signal'
                [sys, dia, ~, ~, S.y] = blood_pressure(S.x, S.Fs);
                msg = {sprintf('BP: %.0f / %.0f mmHg', sys, dia), 'For learning only. This is not a medical diagnosis.'};
            case 'Bonus: Mix White Noise (10 dB)'
                [S.x, ~] = add_white_noise(S.x, 10);
                S.y = S.x;
                msg = {'Mixed 10 dB white noise into signal.'};
        end
        txtOut.Value = msg;
        updatePlots();
    end

    function updatePlots()
        tx = (0:length(S.x)-1) / S.Fs;
        ty = (0:length(S.y)-1) / S.Fs;
        [fx, Px] = compute_fft_spectrum(S.x, S.Fs);
        [fy, Py] = compute_fft_spectrum(S.y, S.Fs);
        plot(ax1, tx, S.x); grid(ax1, 'on');
        plot(ax2, fx, Px); grid(ax2, 'on');
        plot(ax3, ty, S.y); grid(ax3, 'on');
        plot(ax4, fy, Py); grid(ax4, 'on');
    end

    function playIfValid()
        if ~isempty(S.y) && S.Fs >= 1000
            soundsc(S.y, S.Fs);
        end
    end

    function onSave(~, ~)
        if isempty(S.y), return; end
        [fName, fPath] = uiputfile({'*.wav'; '*.csv'}, 'Save Result');
        if isequal(fName, 0), return; end
        outP = fullfile(fPath, fName);
        if endsWith(lower(fName), '.wav')
            yN = S.y / max(1, max(abs(S.y)));
            audiowrite(outP, yN, round(S.Fs));
        else
            writematrix(S.y, outP);
        end
    end
end
