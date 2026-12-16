% Tugas Besar EL 3010 Pengolahan Sinyal Digital
% Bagian A: Baca rekaman suara bersih, cek domain waktu, FFT, dan spektrogram
% Akira Kenji Tanaya - 13224046

clear; close all; clc; % bersihin variabel lama, tutup jendela plot, bersihin command window

% ambil lokasi folder script ini supaya path audio tetap ketemu dari folder mana aja
folder_src = fileparts(mfilename('fullpath'));
file_clean = fullfile(folder_src, '..', 'audio', 'raw', 'my_speech_clean.wav');

% baca file audio -> x = data amplituda suara, Fs = frekuensi sampling (16000 Hz)
[x, Fs] = audioread(file_clean);
x = x - mean(x); % buang DC offset kalau ada biar sinyal simetris di 0

N = length(x);       % total jumlah sampel
t = (0:N-1) / Fs;    % sumbu waktu dalam detik (tiap 1 sampel jaraknya 1/Fs detik)

fprintf('Fs = %d Hz, jumlah sampel = %d, durasi = %.2f detik\n', Fs, N, N/Fs);

%% 1. Plot Domain Waktu
% buat lihat bentuk gelombang suara: kapan diam, kapan mulai ngomong, dan cek gak clipping
figure;
plot(t, x);
grid on;
xlabel('Waktu (s)');
ylabel('Amplituda');
title('Sinyal Speech Bersih - Domain Waktu');

%% 2. Analisis Domain Frekuensi (FFT)
% hitung FFT seluruh sinyal untuk tahu kandungan frekuensinya
X = fft(x);

% geser frekuensi 0 Hz ke tengah supaya simetris dari -Fs/2 sampai +Fs/2
X_shift = fftshift(X);

% bikin sumbu frekuensi dari -Fs/2 sampai +Fs/2 (resolusi = Fs/N)
f = (-N/2 : N/2 - 1) * (Fs / N);

% ubah magnituda ke skala dB; + eps biar gak pernah kena log10(0) = -Inf
mag_dB = 20 * log10(abs(X_shift)/N + eps);

figure;
plot(f, mag_dB);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnituda (dB)');
title('Spektrum Magnituda FFT Sinyal Speech');
xlim([-Fs/2 Fs/2]);

%% 3. Analisis Domain Waktu-Frekuensi (Spektrogram)
% frekuensi terendah yg mau dilihat = 50 Hz -> 1 periode = 1/50 = 20 ms
% di Fs = 16000 Hz, panjang window minimal = 16000 * 0.02 = 320 sampel
% overlap dipakai 50% (setengah panjang window) biar transisi antar frame halus

% a) Coba variasi panjang window (320, 640, 1024) pakai Hamming
% makin panjang window -> resolusi frekuensi makin tajam, tapi resolusi waktu agak kabur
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

% b) Coba variasi tipe window (Rectangular, Hann, Hamming) dengan L = 640
% buat bandingin efek spectral leakage (Rectangular biasanya bocor vertikal)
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

% c) Spektrogram utama yg dipakai buat baca rentang frekuensi suara (f_low dan f_high)
% dari hasil pengamatan FFT & spektrogram: energi utama suara ada di ~80 Hz - 3400 Hz
figure;
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Sinyal Speech Bersih (Hamming, L = 640, Overlap 50%)');
