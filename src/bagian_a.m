script_dir = fileparts(mfilename('fullpath'));
audio_path = fullfile(script_dir, '..', 'audio', 'raw', 'my_speech_clean.wav');
[x, Fs] = audioread(audio_path);
N = length(x);
t = (0:N-1) / Fs;

fprintf('Fs = %d Hz, Durasi = %.2f detik\n', Fs, N/Fs);

figure; 
plot(t, x);
grid on; 
xlabel('Waktu (s)');
ylabel('Amplituda');
title('sinyal Speech Bersih - Domain Waktu');

X= fft(x);
X_shift = fftshift(X);

f=(-N/2:N/2-1)*(Fs/N);
mag_dB= 20 * log10(abs(X_shift)/N + eps);

figure;
plot(f, mag_dB);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnituda (dB)');
title('Spektrum Magnituda FFT Sinyal Speech');
xlim([-Fs/2 Fs/2]);

%% Bagian A.4: Analisis Domain Waktu-Frekuensi (Spektrogram)
f_min = 50;
L_min = Fs / f_min;   % 16000 / 50 = 320 sampel (20 ms)

% --- 1. Variasi Panjang Window (Hamming, overlap 50%) ---
figure;
subplot(1, 3, 1);
spectrogram(x, hamming(320), 160, 1024, Fs, 'yaxis');
title('Hamming L = 320 (20 ms)');

subplot(1, 3, 2);
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Hamming L = 640 (40 ms)');

subplot(1, 3, 3);
spectrogram(x, hamming(1024), 512, 2048, Fs, 'yaxis');
title('Hamming L = 1024 (64 ms)');

% --- 2. Variasi Tipe Window (L = 640, overlap 50%) ---
figure;
subplot(1, 3, 1);
spectrogram(x, rectwin(640), 320, 2048, Fs, 'yaxis');
title('Rectangular (L = 640)');

subplot(1, 3, 2);
spectrogram(x, hann(640), 320, 2048, Fs, 'yaxis');
title('Hann (L = 640)');

subplot(1, 3, 3);
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Hamming (L = 640)');

% --- 3. Spektrogram Utama untuk Laporan ---
figure;
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Sinyal Speech Bersih (Hamming, L = 640, Overlap 50%)');
