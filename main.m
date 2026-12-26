% =========================================================================
% Digital Signal Processing Project - Main Script (main.m)
% Pure MATLAB implementation - NO banned filter or peak-finder functions.
% Only fft, ifft, and conv are used as built-in DSP helpers.
% =========================================================================
clear; clc; close all;

fprintf('====================================================\n');
fprintf('   DSP Goal-Oriented Signal Analyzer (Pure MATLAB)  \n');
fprintf('====================================================\n\n');

% 1. Load initial signal (Audio or CSV/TXT)
[x, Fs, sigName] = load_signal();
x_clean_ref = []; % Used when Bonus White Noise Mixer is applied

% 2. Main goal loop (returns after each result until Exit is chosen)
while true
    fprintf('\n----------------------------------------------------\n');
    fprintf('Loaded Signal: %s | Samples: %d | Fs: %.1f Hz\n', sigName, length(x), Fs);
    fprintf('----------------------------------------------------\n');
    fprintf('Choose a goal:\n');
    fprintf('  1.  Show the signal (Time + FFT spectrum)\n');
    fprintf('  2.  Find the frequencies inside\n');
    fprintf('  3.  Remove noise / hiss\n');
    fprintf('  4.  Separate two mixed sounds\n');
    fprintf('  5.  Keep only low / high sounds\n');
    fprintf('  6.  Measure signal quality (SNR)\n');
    fprintf('  7.  Reduce bit depth (Quantization)\n');
    fprintf('  8.  Add an echo\n');
    fprintf('  9.  Read a heart signal (ECG)\n');
    fprintf(' 10.  Read a brain signal (EEG)\n');
    fprintf(' 11.  Read a blood pressure signal\n');
    fprintf(' 12.  [BONUS] Mix white noise into the signal\n');
    fprintf(' 13.  Load a different signal\n');
    fprintf('  0.  Exit\n');

    choice = input('Enter your choice (0-13): ');
    if isempty(choice) || choice == 0
        fprintf('Exiting DSP Analyzer. Goodbye!\n');
        break;
    end

    y = x; % Default result
    goalTitle = 'Signal Analysis';
    canPlay = true;

    switch choice
        case 1
            % Show the signal
            goalTitle = 'Show the Signal';
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', 'Signal Copy');

        case 2
            % Find the frequencies inside
            goalTitle = 'Dominant Frequencies';
            [peakFreqs, peakAmps] = find_frequencies(x, Fs, 5);
            fprintf('\n--- Frequency Analysis (df = %.4f Hz, Nyquist = %.1f Hz) ---\n', ...
                Fs / length(x), Fs / 2);
            for k = 1:length(peakFreqs)
                fprintf('  Peak %d: %8.2f Hz  (|P1| = %.5f)\n', k, peakFreqs(k), peakAmps(k));
            end
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', 'Analyzed Spectrum');

        case 3
            % Remove noise / hiss
            fprintf('\nChoose noise removal method:\n');
            fprintf('  1. Moving-average filter (conv)\n');
            fprintf('  2. FFT low-pass mask (ifft)\n');
            mChoice = input('Method (1 or 2): ');
            if mChoice == 1
                L = input('Enter moving average window length L (e.g., 9): ');
                y = moving_average(x, L);
                goalTitle = sprintf('Noise Removal (Moving Avg L=%d)', L);
            else
                fc = input('Enter cutoff frequency fc in Hz (e.g., 800): ');
                y = fft_filter_mask(x, Fs, fc, 'lowpass');
                goalTitle = sprintf('Noise Removal (FFT Low-Pass fc=%.0f Hz)', fc);
            end
            if ~isempty(x_clean_ref) && length(x_clean_ref) == length(x)
                snrIn  = measure_snr(x_clean_ref, x - x_clean_ref);
                snrOut = measure_snr(x_clean_ref, y - x_clean_ref);
                fprintf('Input SNR: %.2f dB | Output SNR: %.2f dB | SNR Gain: %+.2f dB\n', ...
                    snrIn, snrOut, snrOut - snrIn);
            else
                estSnr = measure_snr(y, x - y);
                fprintf('Estimated Output SNR (vs residual): %.2f dB\n', estSnr);
            end
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', 'Denoised Signal');

        case 4
            % Separate two mixed sounds
            fc = input('Enter cutoff frequency between the two sounds (Hz): ');
            [lowSound, highSound] = separate_sounds(x, Fs, fc);
            subChoice = input('Which separated sound to inspect/save? (1=Low, 2=High): ');
            if subChoice == 2
                y = highSound;
                goalTitle = sprintf('Separated High Sound (> %.0f Hz)', fc);
            else
                y = lowSound;
                goalTitle = sprintf('Separated Low Sound (<= %.0f Hz)', fc);
            end
            plot_comparison(x, y, Fs, goalTitle, 'Mixed Original', goalTitle);

        case 5
            % Keep only low / high sounds
            fMode = input('Keep (1) Low sounds or (2) High sounds? ');
            fc = input('Enter cutoff frequency fc (Hz): ');
            if fMode == 2
                y = fft_filter_mask(x, Fs, fc, 'highpass');
                goalTitle = sprintf('High-Pass Filtered (> %.0f Hz)', fc);
            else
                y = fft_filter_mask(x, Fs, fc, 'lowpass');
                goalTitle = sprintf('Low-Pass Filtered (<= %.0f Hz)', fc);
            end
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', goalTitle);

        case 6
            % Measure signal quality (SNR)
            if ~isempty(x_clean_ref) && length(x_clean_ref) == length(x)
                noiseVec = x - x_clean_ref;
                sigVec = x_clean_ref;
                fprintf('Computing exact SNR against stored clean reference...\n');
            else
                W = input('Enter smoothing window L to estimate signal vs noise (e.g., 11): ');
                sigVec = moving_average(x, W);
                noiseVec = x - sigVec;
                fprintf('Computing estimated SNR from smoothed signal residual...\n');
            end
            snrDb = measure_snr(sigVec, noiseVec);
            y = sigVec;
            goalTitle = sprintf('Signal Quality SNR = %.2f dB', snrDb);
            fprintf('Measured SNR = %.2f dB\n', snrDb);
            plot_comparison(x, y, Fs, goalTitle, 'Measured Signal', 'Estimated Clean Signal');

        case 7
            % Reduce bit depth (Quantization)
            N = input('Enter bit depth N (1 to 16, e.g., 4): ');
            [y, qErr, qSnr, stepSize] = reduce_bit_depth(x, N);
            fprintf('Quantization with %d bits | Step = %.6f | Max Err = %.6f | SNR = %.2f dB\n', ...
                N, stepSize, max(abs(qErr)), qSnr);
            goalTitle = sprintf('Quantized (%d bits, SNR=%.2f dB)', N, qSnr);
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', goalTitle);

        case 8
            % Add an echo
            delaySec = input('Enter echo delay in seconds (e.g., 0.25): ');
            y = add_echo(x, Fs, delaySec, 0.5);
            goalTitle = sprintf('Echo Added (delay = %.2f s, gain = 0.5)', delaySec);
            plot_comparison(x, y, Fs, goalTitle, 'Original Signal', 'Signal with Echo');

        case 9
            % Read a heart signal (ECG)
            canPlay = false;
            [bpm, rIdx, y] = heart_rate(x, Fs);
            goalTitle = sprintf('ECG Analysis (HR = %.1f bpm)', bpm);
            plot_comparison(x, y, Fs, goalTitle, 'Raw ECG', 'Smoothed ECG & R-Peaks');
            % Overlay detected R-peaks on Result subplot
            subplot(2,2,3); hold on;
            plot((rIdx - 1) / Fs, y(rIdx), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 5);
            hold off;

        case 10
            % Read a brain signal (EEG)
            canPlay = false;
            [strongestBand, bandPowers, y] = eeg_analysis(x, Fs);
            goalTitle = sprintf('EEG Analysis (Strongest: %s)', strongestBand);
            plot_comparison(x, y, Fs, goalTitle, 'Raw EEG', ['Filtered ' strongestBand ' Rhythm']);

        case 11
            % Read a blood pressure signal
            canPlay = false;
            [sysVal, diaVal, pIdx, tIdx, y] = blood_pressure(x, Fs);
            goalTitle = sprintf('Blood Pressure (%.0f / %.0f mmHg)', sysVal, diaVal);
            plot_comparison(x, y, Fs, goalTitle, 'Raw BP Signal', 'Smoothed BP (Peaks & Troughs)');
            subplot(2,2,3); hold on;
            plot((pIdx - 1) / Fs, y(pIdx), 'r^', 'MarkerFaceColor', 'r');
            plot((tIdx - 1) / Fs, y(tIdx), 'gv', 'MarkerFaceColor', 'g');
            hold off;

        case 12
            % BONUS: Mix white noise
            targetSnr = input('Enter target white noise SNR in dB (e.g., 10): ');
            x_clean_ref = x;
            [x, ~] = add_white_noise(x, targetSnr);
            y = x;
            sigName = [sigName ' + WhiteNoise'];
            goalTitle = sprintf('Mixed White Noise (Target SNR = %.1f dB)', targetSnr);
            fprintf('White noise mixed! Now run Option 3 (Remove Noise) to see SNR Gain.\n');
            plot_comparison(x_clean_ref, y, Fs, goalTitle, 'Clean Signal', 'Noisy Signal');

        case 13
            [x, Fs, sigName] = load_signal();
            x_clean_ref = [];
            continue;

        otherwise
            fprintf('Invalid option. Please select 0-13.\n');
            continue;
    end

    % Optional audio playback with soundsc
    if canPlay && Fs >= 1000
        playAns = input('Play original (1), result (2), or skip (0)? ', 's');
        if strcmp(playAns, '1')
            soundsc(x, Fs);
        elseif strcmp(playAns, '2')
            soundsc(y, Fs);
        end
    end

    % Optional save result with audiowrite or writematrix
    saveAns = input('Save the result signal to disk? (y/n): ', 's');
    if strcmpi(saveAns, 'y')
        save_result(y, Fs);
    end
end
