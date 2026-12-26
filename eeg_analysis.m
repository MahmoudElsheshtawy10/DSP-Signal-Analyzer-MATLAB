function [strongestBand, bandPowers, y_band] = eeg_analysis(x, Fs)
% EEG_ANALYSIS Computes FFT band power in delta/theta/alpha/beta and explains state.
    [f, P1] = compute_fft_spectrum(x, Fs);
    powerSpec = P1 .^ 2;

    deltaP = sum(powerSpec(f >= 0.5 & f < 4));
    thetaP = sum(powerSpec(f >= 4   & f < 8));
    alphaP = sum(powerSpec(f >= 8   & f < 13));
    betaP  = sum(powerSpec(f >= 13  & f <= 30));

    bandNames  = {'Delta (0.5-4 Hz)', 'Theta (4-8 Hz)', 'Alpha (8-13 Hz)', 'Beta (13-30 Hz)'};
    bandShorts = {'Delta', 'Theta', 'Alpha', 'Beta'};
    bandLimits = [0.5 4; 4 8; 8 13; 13 30];
    bandPowers = [deltaP, thetaP, alphaP, betaP];
    totalP = sum(bandPowers) + 1e-12;

    [~, maxIdx] = max(bandPowers);
    strongestBand = bandShorts{maxIdx};

    % Extract strongest band waveform for visual comparison
    y_band = fft_filter_mask(x, Fs, bandLimits(maxIdx, 2), 'lowpass');
    y_band = fft_filter_mask(y_band, Fs, bandLimits(maxIdx, 1), 'highpass');

    fprintf('\n--- EEG Brain Activity Summary ---\n');
    for k = 1:4
        fprintf('  %-18s: %5.1f%%\n', bandNames{k}, 100 * bandPowers(k) / totalP);
    end
    fprintf('Strongest Band: %s\n', bandNames{maxIdx});
    switch maxIdx
        case 1
            fprintf('Interpretation: Delta points to deep sleep.\n');
        case 2
            fprintf('Interpretation: Theta points to drowsiness.\n');
        case 3
            fprintf('Interpretation: Alpha points to a relaxed state with eyes closed.\n');
        case 4
            fprintf('Interpretation: Beta points to being awake and alert.\n');
    end
    fprintf('For learning only. This is not a medical diagnosis.\n');
end
