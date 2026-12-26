function plot_comparison(x, y, Fs, figTitle, origLabel, resLabel)
% PLOT_COMPARISON Shows original and result in one figure (time & FFT spectrum).
    x = x(:);
    y = y(:);
    tx = (0:length(x)-1)' / Fs;
    ty = (0:length(y)-1)' / Fs;

    [fx, P1x] = compute_fft_spectrum(x, Fs);
    [fy, P1y] = compute_fft_spectrum(y, Fs);

    figure('Name', figTitle, 'NumberTitle', 'off', 'Color', 'w');

    % 1. Original Time Signal
    subplot(2, 2, 1);
    if length(x) <= 120
        stem(tx, x, 'filled', 'MarkerSize', 4);
    else
        plot(tx, x, 'LineWidth', 1.1);
    end
    grid on;
    title([origLabel ' (Time Domain)']);
    xlabel('Time (s)');
    ylabel('Amplitude');

    % 2. Original Frequency Spectrum
    subplot(2, 2, 2);
    plot(fx, P1x, 'LineWidth', 1.1);
    grid on;
    title([origLabel ' (FFT Spectrum)']);
    xlabel('Frequency (Hz)');
    ylabel('|P1(f)|');

    % 3. Result Time Signal
    subplot(2, 2, 3);
    if length(y) <= 120
        stem(ty, y, 'filled', 'Color', [0.05 0.55 0.35], 'MarkerSize', 4);
    else
        plot(ty, y, 'Color', [0.05 0.55 0.35], 'LineWidth', 1.1);
    end
    grid on;
    title([resLabel ' (Time Domain)']);
    xlabel('Time (s)');
    ylabel('Amplitude');

    % 4. Result Frequency Spectrum
    subplot(2, 2, 4);
    plot(fy, P1y, 'Color', [0.05 0.55 0.35], 'LineWidth', 1.1);
    grid on;
    title([resLabel ' (FFT Spectrum)']);
    xlabel('Frequency (Hz)');
    ylabel('|P1(f)|');

    sgtitle(figTitle, 'FontWeight', 'bold');
end
