% Tugas Besar EL 3010 Pengolahan Sinyal Digital
% Bagian A: Baca rekaman suara bersih, cek domain waktu, FFT, spektrogram,
% dan hitung rentang frekuensi speech dari energi kumulatif
% Akira Kenji Tanaya - 13224046

clear; close all; clc; % bersihin variabel lama, tutup jendela plot, bersihin command window

% ambil lokasi folder script ini supaya path audio tetap ketemu dari folder mana aja
folder_src = fileparts(mfilename('fullpath'));
file_clean = fullfile(folder_src, '..', 'audio', 'raw', 'my_speech_clean.wav');

% baca file audio -> x = data amplituda suara, Fs = frekuensi sampling (16000 Hz)
[x, Fs] = audioread(file_clean);
x = x - mean(x); % buang DC offset kalau ada biar sinyal simetris di 0

N = length(x); % total jumlah sampel
t = (0:N-1) / Fs; % sumbu waktu dalam detik (tiap 1 sampel jaraknya 1/Fs detik)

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

% sumbu frekuensi untuk spektrum yang sudah di-fftshift (resolusi = Fs/N)
% floor/ceil dipakai supaya benar juga untuk N ganjil
f = (-floor(N/2) : ceil(N/2) - 1) * (Fs / N);

% ubah magnituda ke skala dB; + eps biar gak pernah kena log10(0) = -Inf
mag_dB = 20 * log10(abs(X_shift)/N + eps);

figure;
% (atas) spektrum dua sisi, -Fs/2 sampai +Fs/2
subplot(2, 1, 1);
plot(f, mag_dB);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnituda (dB)');
title('Spektrum Magnituda FFT Sinyal Speech (Two-Sided dengan fftshift)');
xlim([-Fs/2 Fs/2]);

% (bawah) cukup frekuensi positif 0 sampai Fs/2, karena sinyal riil -> spektrum simetris
subplot(2, 1, 2);
plot(f(f >= 0), mag_dB(f >= 0));
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnituda (dB)');
title('Spektrum Magnituda FFT Sinyal Speech (Positif 0 - Fs/2)');
xlim([0 Fs/2]);

%% 3. Analisis Domain Waktu-Frekuensi (Spektrogram)
% frekuensi terendah yg mau dilihat = 50 Hz -> 1 periode = 1/50 = 20 ms
% di Fs = 16000 Hz, panjang window minimal = 16000 * 0.02 = 320 sampel
% overlap dipakai 50% (setengah panjang window) biar transisi antar frame halus

% variasi panjang window (Hamming: 320, 640, 1024) dan tipe window
% (Rectangular, Hann, Blackman pada L = 640), semuanya dalam satu figure 2 x 3
% makin panjang window -> resolusi frekuensi makin tajam, tapi resolusi waktu agak kabur
% Rectangular biasanya bocor vertikal (spectral leakage) karena sidelobe tinggi
figure('Position', [100 100 1000 700]);
subplot(2, 3, 1);
spectrogram(x, hamming(320), 160, 1024, Fs, 'yaxis');
title('Hamming, L = 320 (20 ms)'); ylim([0 5]);

subplot(2, 3, 2);
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Hamming, L = 640 (40 ms)'); ylim([0 5]);

subplot(2, 3, 3);
spectrogram(x, hamming(1024), 512, 2048, Fs, 'yaxis');
title('Hamming, L = 1024 (64 ms)'); ylim([0 5]);

subplot(2, 3, 4);
spectrogram(x, rectwin(640), 320, 2048, Fs, 'yaxis');
title('Rectangular, L = 640 (40 ms)'); ylim([0 5]);

subplot(2, 3, 5);
spectrogram(x, hann(640), 320, 2048, Fs, 'yaxis');
title('Hann, L = 640 (40 ms)'); ylim([0 5]);

subplot(2, 3, 6);
spectrogram(x, blackman(640), 320, 2048, Fs, 'yaxis');
title('Blackman, L = 640 (40 ms)'); ylim([0 5]);
sgtitle('Perbandingan Panjang Window (Atas) dan Tipe Window (Bawah) - Overlap 50%');

% spektrogram utama yg dipakai buat baca rentang frekuensi suara (f_low dan f_high)
figure;
spectrogram(x, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Sinyal Speech Bersih (Hamming, L = 640, Overlap 50%)');

%% 4. Rentang Frekuensi Speech dari Energi Kumulatif
% ambil separuh spektrum (frekuensi positif saja), energi = kuadrat magnituda FFT
n_half = floor(N/2) + 1;
f_pos = (0:n_half-1)' * (Fs / N);
E = abs(X(1:n_half)).^2;

% energi kumulatif ternormalisasi: berapa bagian energi total yg sudah terkumpul sampai frekuensi f
E_cum = cumsum(E) / sum(E);

% frekuensi tempat energi kumulatif pertama kali mencapai 1% dan 99%
f_01 = f_pos(find(E_cum >= 0.01, 1));
f_99 = f_pos(find(E_cum >= 0.99, 1));
fprintf('Rentang 1%% - 99%% energi kumulatif: %.1f Hz - %.1f Hz\n', f_01, f_99);

% persentase energi total yg tercakup oleh beberapa kandidat rentang [f_low, f_high]
kandidat = [80 3400; 100 3400; 300 3400];
for k = 1:size(kandidat, 1)
    mask = (f_pos >= kandidat(k,1)) & (f_pos <= kandidat(k,2));
    fprintf('Rentang [%d Hz, %d Hz] mencakup %.2f%% energi total\n', ...
        kandidat(k,1), kandidat(k,2), 100 * sum(E(mask)) / sum(E));
end

% rentang yg dipilih untuk Bagian C: f_low = 80 Hz, f_high = 3400 Hz
