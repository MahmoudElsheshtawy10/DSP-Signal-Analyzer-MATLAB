# DSP Goal-Oriented Signal Analyzer (Pure MATLAB)

A modular, goal-oriented **Digital Signal Processing (DSP)** suite built in **pure MATLAB**[cite: 2]. Users select a high-level goal—such as removing noise, separating mixed sounds, or analyzing medical recordings—and the program automatically applies the corresponding hand-written algorithm.

Every analysis generates a single figure comparing the **original** and **processed** signals in both the **Time Domain** and **Frequency Domain (FFT)**[cite: 1, 2].

---

## Features & Supported Goals

| Goal | Background Algorithm |
| :--- | :--- |
| **Show the signal** | Time plot (`stem` for short signals) + one-sided FFT amplitude spectrum `\|P1(f)\|` |
| **Find frequencies inside** | Manual peak detection on `\|P1(f)\|` (step `Fs/L`, up to `Fs/2`) |
| **Remove noise / hiss** | Moving-average filter via `conv(x, ones(1,L)/L, 'same')` or FFT low-pass mask |
| **Separate two mixed sounds** | Symmetric FFT mask on `min(f, Fs - f)` + `ifft` |
| **Keep only low / high sounds** | Runtime cutoff FFT low-pass / high-pass mask + `ifft` |
| **Measure signal quality** | `SNR (dB) = 10 * log10(P_signal / P_noise)` |
| **Reduce bit depth** | Uniform N-bit quantization, error signal, and SNR calculation |
| **Add an echo** | Convolution with `h(n) = δ(n) + 0.5δ(n - D)` |
| **Read a heart signal (ECG)** | Moving average + threshold for R-peaks → Heart Rate (bpm) |
| **Read a brain signal (EEG)** | FFT band power (Delta, Theta, Alpha, Beta) + dominant state |
| **Read a blood pressure signal** | Moving average + manual peak/trough detection (Systolic / Diastolic mmHg) |

### Bonus Features Included
- **White Noise Mixer (`add_white_noise.m`)**: Inject white Gaussian noise to test filtering performance and measure SNR gain[cite: 2].
- **Graphical User Interface (`dsp_gui.m`)**: Interactive MATLAB GUI alongside the classic CLI menu (`main.m`)[cite: 2].

---

## Strict Pure-MATLAB Constraints

- **No banned built-in DSP helpers** are used (no `lowpass`, `highpass`, `bandpass`, `filtfilt`, `movmean`, `smoothdata`, or `findpeaks`)[cite: 2].
- Only core MATLAB primitives **`fft`**, **`ifft`**, and **`conv`** are used[cite: 2].
- Each algorithm is modularized into its own `.m` function file[cite: 2].

---

## Project Structure

```text
DSP_MATLAB_Project/
├── main.m                  # Main CLI menu-driven script
├── dsp_gui.m               # Interactive GUI (Bonus)
├── generate_test_signals.m # Generates sample audio & medical test files
├── load_signal.m           # Loads .wav / .csv / .txt signals
├── save_result.m           # Saves processed audio or data
├── plot_comparison.m       # 2x2 subplot (Time & FFT comparison)
├── compute_fft_spectrum.m  # One-sided FFT amplitude spectrum helper
├── manual_find_peaks.m     # Hand-written local-maxima peak finder
├── moving_average.m        # Manual moving-average filter using conv
├── find_frequencies.m      # Dominant frequency detector
├── fft_filter_mask.m       # Symmetric FFT LP/HP filter mask
├── separate_sounds.m       # Splits mixed sounds via FFT mask
├── measure_snr.m           # Signal-to-Noise Ratio (dB) calculator
├── reduce_bit_depth.m      # N-bit quantization & error analysis
├── add_echo.m              # Echo effect via convolution
├── add_white_noise.m       # White noise mixer (Bonus)
├── heart_rate.m            # ECG R-peak & bpm analysis
├── eeg_analysis.m          # EEG band power analysis
└── blood_pressure.m        # Blood pressure systolic/diastolic analysis
