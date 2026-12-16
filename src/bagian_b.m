clear; close all; clc;

%% 1. Baca sinyal speech bersih
script_dir = fileparts(mfilename('fullpath'));
[my_speech, Fs] = audioread(fullfile(script_dir, '..', 'audio', 'raw','my_speech_clean.wav'));
my_speech = my_speech - mean(my_speech);   % hilangkan DC offset
N = length(my_speech);

% Hitung daya sinyal speech
P_speech = mean(my_speech.^2);

%% 2. Buat White Noise & Pink Noise, lalu Normalisasi Daya = 1
rng(42);                                   % seed tetap agar hasil konsistentiap di-run
white_raw = randn(N, 1);                   % white noise sepanjang N

% Buat pink noise via FFT (magnituda ~ 1/sqrt(f) pada pita audio >= 20 Hz,
% setara perilaku fungsi pinknoise MATLAB agar tidak menumpuk di infrasonik < 20 Hz)
W = fft(randn(N, 1));
f_bin = (0:N-1)';
f_bin(f_bin > N/2) = N - f_bin(f_bin > N/2);  % simetri frekuensi FFT
f_hz = f_bin * (Fs / N);
f_hz(f_hz < 20) = 20;                         % batas bawah pita audio (20 Hz)
pink_raw = real(ifft(W ./ sqrt(f_hz)));
pink_raw = pink_raw - mean(pink_raw);

% Normalisasi agar daya masing-masing noise = 1
white_norm = white_raw / sqrt(mean(white_raw.^2));
pink_norm  = pink_raw  / sqrt(mean(pink_raw.^2));

%% 3. Buat Sinyal Campuran untuk SNR 0 dB dan 6 dB
% --- Kasus SNR = 0 dB ---
P_noise_0dB = P_speech / (10^(0/10));
noisy_white_0dB = my_speech + sqrt(P_noise_0dB) * white_norm;
noisy_pink_0dB  = my_speech + sqrt(P_noise_0dB) * pink_norm;

% --- Kasus SNR = 6 dB ---
P_noise_6dB = P_speech / (10^(6/10));
noisy_white_6dB = my_speech + sqrt(P_noise_6dB) * white_norm;
noisy_pink_6dB  = my_speech + sqrt(P_noise_6dB) * pink_norm;

% Verifikasi SNR aktual di Command Window
fprintf('SNR White (target 0 dB) : %.2f dB\n', 10*log10(P_speech /mean((noisy_white_0dB - my_speech).^2)));
fprintf('SNR Pink  (target 0 dB) : %.2f dB\n', 10*log10(P_speech /mean((noisy_pink_0dB  - my_speech).^2)));
fprintf('SNR White (target 6 dB) : %.2f dB\n', 10*log10(P_speech /mean((noisy_white_6dB - my_speech).^2)));
fprintf('SNR Pink  (target 6 dB) : %.2f dB\n', 10*log10(P_speech /mean((noisy_pink_6dB  - my_speech).^2)));

%% 4. Baca Rekaman Ambient & Simpan Audio Noisy (.wav)
raw_dir   = fullfile(script_dir, '..', 'audio', 'raw');
noisy_dir = fullfile(script_dir, '..', 'audio', 'noisy');
fig_dir   = fullfile(script_dir, '..', 'figures');

[noisy_ambient, Fs_amb] = audioread(fullfile(raw_dir, 'my_speech_ambient.wav'));
noisy_ambient = noisy_ambient - mean(noisy_ambient);

% Simpan file audio noisy (kasus SNR 0 dB, 6 dB, dan ambient)
audiowrite(fullfile(noisy_dir, 'noisy_speech_white_0dB.wav'), noisy_white_0dB, Fs);
audiowrite(fullfile(noisy_dir, 'noisy_speech_pink_0dB.wav'),  noisy_pink_0dB,  Fs);
audiowrite(fullfile(noisy_dir, 'noisy_speech_white_6dB.wav'), noisy_white_6dB, Fs);
audiowrite(fullfile(noisy_dir, 'noisy_speech_pink_6dB.wav'),  noisy_pink_6dB,  Fs);
audiowrite(fullfile(noisy_dir, 'noisy_speech_ambient.wav'),   noisy_ambient,   Fs_amb);

%% 5. Plot Domain Waktu & Spektrogram Sinyal Noisy (SNR 0 dB & Ambient)
t     = (0:N-1) / Fs;
t_amb = (0:length(noisy_ambient)-1) / Fs_amb;

% --- Plot Domain Waktu ---
fig1 = figure('Position', [100 100 900 700]);
subplot(3,1,1); plot(t, noisy_white_0dB); grid on;
title('Noisy Speech - White Noise (SNR 0 dB)'); ylabel('Amplituda');

subplot(3,1,2); plot(t, noisy_pink_0dB); grid on;
title('Noisy Speech - Pink Noise (SNR 0 dB)'); ylabel('Amplituda');

subplot(3,1,3); plot(t_amb, noisy_ambient); grid on;
title('Noisy Speech - Ambient Noise'); xlabel('Waktu (s)'); ylabel('Amplituda');
saveas(fig1, fullfile(fig_dir, 'partB_1_noisy_time_domain.png'));

% --- Plot Spektrogram (White vs Pink vs Ambient) ---
fig2 = figure('Position', [100 100 1000 750]);
subplot(3,1,1);
spectrogram(noisy_white_0dB, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Noisy Speech - White Noise (SNR 0 dB)');

subplot(3,1,2);
spectrogram(noisy_pink_0dB, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Noisy Speech - Pink Noise (SNR 0 dB)');

subplot(3,1,3);
spectrogram(noisy_ambient, hamming(640), 320, 2048, Fs_amb, 'yaxis');
title('Spektrogram Noisy Speech - Ambient Noise');
saveas(fig2, fullfile(fig_dir, 'partB_2_noisy_spectrogram.png'));

fprintf('Audio noisy dan plot Bagian B berhasil disimpan.\n');

