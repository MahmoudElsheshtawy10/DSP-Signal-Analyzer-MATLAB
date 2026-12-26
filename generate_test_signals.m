% GENERATE_TEST_SIGNALS Creates sample WAV and CSV files to test all goals.
clear; clc;

% 1. Mixed sounds (300 Hz + 1800 Hz)
Fs_audio = 8000;
t = (0:1/Fs_audio:1.2)';
mixed = 0.55 * sin(2*pi*300*t) + 0.45 * sin(2*pi*1800*t);
audiowrite('mixed_sounds.wav', mixed, Fs_audio);

% 2. Noisy tone (440 Hz + hiss)
noisy = 0.65 * sin(2*pi*440*t) + 0.2 * sin(2*pi*3000*t) + 0.1 * randn(size(t));
noisy = 0.9 * noisy / max(abs(noisy));
audiowrite('noisy_tone.wav', noisy, Fs_audio);

% 3. ECG Heart Signal (75 bpm, Fs = 250 Hz)
Fs_med = 250;
t_ecg = (0:1/Fs_med:6)';
period = 60 / 75;
ph = mod(t_ecg, period) / period;
ecg = 0.15*exp(-((ph-0.16)/0.025).^2) - 0.15*exp(-((ph-0.275)/0.008).^2) ...
    + 1.15*exp(-((ph-0.30)/0.01).^2) - 0.28*exp(-((ph-0.325)/0.01).^2) ...
    + 0.32*exp(-((ph-0.52)/0.045).^2) + 0.02*randn(size(t_ecg));
writematrix(ecg, 'ecg_test.csv');

% 4. EEG Alpha Signal (10 Hz dominant, Fs = 250 Hz)
t_eeg = (0:1/Fs_med:4)';
eeg = 20*sin(2*pi*10.2*t_eeg) + 4*sin(2*pi*2*t_eeg) + 4*sin(2*pi*20*t_eeg) + 2*randn(size(t_eeg));
writematrix(eeg, 'eeg_alpha.csv');

% 5. Arterial Blood Pressure (115/75 mmHg, Fs = 125 Hz)
Fs_bp = 125;
t_bp = (0:1/Fs_bp:6)';
ph_bp = mod(t_bp, 60/72) / (60/72);
shape = min(1, 0.95*exp(-((ph_bp-0.18)/0.09).^2) + 0.42*exp(-((ph_bp-0.42)/0.13).^2));
bp = 75 + (115 - 75) * shape + 0.8 * randn(size(t_bp));
writematrix(bp, 'bp_test.csv');

fprintf('Generated: mixed_sounds.wav, noisy_tone.wav, ecg_test.csv, eeg_alpha.csv, bp_test.csv\n');
