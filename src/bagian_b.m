% Tugas Besar EL 3010 Pengolahan Sinyal Digital
% Bagian B: Bikin white noise & pink noise, campur ke speech (SNR 0 dB & 6 dB),
%           plus baca rekaman ambient noise
% Akira Kenji Tanaya - 13224046

clear; close all; clc;

%% 1. Baca sinyal speech bersih
folder_src = fileparts(mfilename('fullpath'));
folder_raw = fullfile(folder_src, '..', 'audio', 'raw');
folder_noisy = fullfile(folder_src, '..', 'audio', 'noisy');
folder_fig = fullfile(folder_src, '..', 'figures');

[my_speech, Fs] = audioread(fullfile(folder_raw, 'my_speech_clean.wav'));
my_speech = my_speech - mean(my_speech); % buang DC offset
N = length(my_speech);

% daya rata-rata sinyal speech (rumus daya = rata-rata kuadrat amplituda)
P_speech = mean(my_speech.^2);

%% 2. Generate White Noise dan Pink Noise
rng(42); % kunci random seed biar hasil noise-nya gak berubah-ubah tiap di-run

% white noise: spektrumnya rata di semua frekuensi, langsung pakai randn
white_raw = randn(N, 1);

% pink noise: karena Audio Toolbox gak ada, bikin manual lewat FFT
% prinsipnya daya pink noise ~ 1/f, jadi magnitudanya dikali 1/sqrt(f)
W = fft(randn(N, 1));
f_bin = (0:N-1)';
f_bin(f_bin > N/2) = N - f_bin(f_bin > N/2); % bagian kanan FFT cerminan bagian kiri
f_hz = f_bin * (Fs / N);
f_hz(f_hz < 20) = 20; % batasi di 20 Hz (batas bawah pendengaran) biar gak numpuk di infrasonik
pink_raw = real(ifft(W ./ sqrt(f_hz)));
pink_raw = pink_raw - mean(pink_raw);

% normalisasi kedua noise biar dayanya jadi tepat = 1 (lebih gampang atur SNR)
white_norm = white_raw / sqrt(mean(white_raw.^2));
pink_norm = pink_raw / sqrt(mean(pink_raw.^2));

%% 3. Campur Speech + Noise pada SNR 0 dB dan 6 dB
% dari rumus SNR(dB) = 10*log10(P_speech / P_noise), maka:
% P_noise_target = P_speech / 10^(SNR/10)
% karena noise_norm dayanya = 1, amplitudanya tinggal dikali sqrt(P_noise_target)

% Kasus SNR = 0 dB (daya noise sama besar dengan daya speech)
P_noise_0 = P_speech / (10^(0/10));
noisy_white_0dB = my_speech + sqrt(P_noise_0) * white_norm;
noisy_pink_0dB = my_speech + sqrt(P_noise_0) * pink_norm;

% Kasus SNR = 6 dB (daya speech ~4x lebih besar dari daya noise)
P_noise_6 = P_speech / (10^(6/10));
noisy_white_6dB = my_speech + sqrt(P_noise_6) * white_norm;
noisy_pink_6dB = my_speech + sqrt(P_noise_6) * pink_norm;

% cek apakah SNR hasil campuran beneran pas 0 dB dan 6 dB
fprintf('Cek SNR White (0 dB): %.2f dB\n', 10*log10(P_speech / mean((noisy_white_0dB - my_speech).^2)));
fprintf('Cek SNR Pink  (0 dB): %.2f dB\n', 10*log10(P_speech / mean((noisy_pink_0dB - my_speech).^2)));
fprintf('Cek SNR White (6 dB): %.2f dB\n', 10*log10(P_speech / mean((noisy_white_6dB - my_speech).^2)));
fprintf('Cek SNR Pink  (6 dB): %.2f dB\n', 10*log10(P_speech / mean((noisy_pink_6dB - my_speech).^2)));

% catatan: untuk dengar perbedaan pakai soundsc(sinyal, Fs) di command window
% misal: soundsc(noisy_white_0dB, Fs) lalu bandingin sama soundsc(noisy_pink_0dB, Fs)

%% 4. Baca Rekaman Ambient & Simpan Semua Audio Noisy (.wav)
[noisy_ambient, Fs_amb] = audioread(fullfile(folder_raw, 'my_speech_ambient.wav'));
noisy_ambient = noisy_ambient - mean(noisy_ambient);

% simpan ke folder audio/noisy biar nanti Bagian C tinggal baca
audiowrite(fullfile(folder_noisy, 'noisy_speech_white_0dB.wav'), noisy_white_0dB, Fs);
audiowrite(fullfile(folder_noisy, 'noisy_speech_pink_0dB.wav'), noisy_pink_0dB, Fs);
audiowrite(fullfile(folder_noisy, 'noisy_speech_white_6dB.wav'), noisy_white_6dB, Fs);
audiowrite(fullfile(folder_noisy, 'noisy_speech_pink_6dB.wav'), noisy_pink_6dB, Fs);
audiowrite(fullfile(folder_noisy, 'noisy_speech_ambient.wav'), noisy_ambient, Fs_amb);

%% 5. Plot Domain Waktu & Spektrogram Sinyal Noisy (buat laporan & diskusi)
t = (0:N-1) / Fs;
t_amb = (0:length(noisy_ambient)-1) / Fs_amb;

% plot domain waktu ketiga jenis noise
fig1 = figure('Position', [100 100 900 700]);
subplot(3,1,1); plot(t, noisy_white_0dB); grid on;
title('Noisy Speech - White Noise (SNR 0 dB)'); ylabel('Amplituda');

subplot(3,1,2); plot(t, noisy_pink_0dB); grid on;
title('Noisy Speech - Pink Noise (SNR 0 dB)'); ylabel('Amplituda');

subplot(3,1,3); plot(t_amb, noisy_ambient); grid on;
title('Noisy Speech - Ambient Noise'); xlabel('Waktu (s)'); ylabel('Amplituda');
saveas(fig1, fullfile(folder_fig, 'partB_1_noisy_time_domain.png'));

% plot spektrogram biar kelihatan beda spektrum white noise vs pink noise vs ambient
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
saveas(fig2, fullfile(folder_fig, 'partB_2_noisy_spectrogram.png'));
