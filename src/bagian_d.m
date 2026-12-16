% Tugas Besar EL 3010 Pengolahan Sinyal Digital
% Bagian D: Evaluasi visual (spektrogram) dan kuantitatif (SNR_imp)
% Akira Kenji Tanaya - 13224046

clear; close all; clc;

%% 1. Baca Sinyal Bersih, Noisy, dan Hasil Filter (Enhanced)
folder_src = fileparts(mfilename('fullpath'));
folder_raw = fullfile(folder_src, '..', 'audio', 'raw');
folder_noisy = fullfile(folder_src, '..', 'audio', 'noisy');
folder_enh = fullfile(folder_src, '..', 'audio', 'enhanced');
folder_fig = fullfile(folder_src, '..', 'figures');

[clean, Fs] = audioread(fullfile(folder_raw, 'my_speech_clean.wav'));
[nw_0, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_white_0dB.wav'));
[ew_0, ~] = audioread(fullfile(folder_enh, 'enhanced_speech_white_0dB.wav'));
[nw_6, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_white_6dB.wav'));
[ew_6, ~] = audioread(fullfile(folder_enh, 'enhanced_speech_white_6dB.wav'));

[np_0, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_pink_0dB.wav'));
[ep_0, ~] = audioread(fullfile(folder_enh, 'enhanced_speech_pink_0dB.wav'));
[np_6, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_pink_6dB.wav'));
[ep_6, ~] = audioread(fullfile(folder_enh, 'enhanced_speech_pink_6dB.wav'));

[n_amb, Fs_amb] = audioread(fullfile(folder_noisy, 'noisy_speech_ambient.wav'));
[e_amb, ~] = audioread(fullfile(folder_enh, 'enhanced_speech_ambient.wav'));

clean = clean - mean(clean);
t = (0:length(clean)-1)' / Fs;

%% 2. Bandingkan Spektrogram noisy_speech_white vs enhanced_speech_white
% pakai clim([-140 -40]) supaya skala warna atas & bawah sama persis (adil buat dibandingkan)

% Kasus SNR 0 dB
fig1 = figure('Position', [100 100 1000 700]);
subplot(2, 1, 1);
spectrogram(nw_0, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram noisy\_speech\_white (SNR 0 dB) - Sebelum Filter');
clim([-140 -40]);

subplot(2, 1, 2);
spectrogram(ew_0, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram enhanced\_speech\_white (SNR 0 dB) - Sesudah Bandpass Filter (80-3400 Hz)');
clim([-140 -40]);
saveas(fig1, fullfile(folder_fig, 'partD_1_spectrogram_white_0dB.png'));

% Kasus SNR 6 dB
fig2 = figure('Position', [100 100 1000 700]);
subplot(2, 1, 1);
spectrogram(nw_6, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram noisy\_speech\_white (SNR 6 dB) - Sebelum Filter');
clim([-140 -40]);

subplot(2, 1, 2);
spectrogram(ew_6, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram enhanced\_speech\_white (SNR 6 dB) - Sesudah Bandpass Filter (80-3400 Hz)');
clim([-140 -40]);
saveas(fig2, fullfile(folder_fig, 'partD_2_spectrogram_white_6dB.png'));

%% 3. Hitung SNR_imp = SNR_enhanced - SNR_noisy
% sesuai hint di soal: pisahkan segmen pas lagi diam (noise doang) vs pas lagi ngomong (speech + noise)
% dari grafik waktu di Bagian A, jeda diam ada di 0.6-2.5 s dan 14.2-16.5 s
diam = (t >= 0.6 & t <= 2.5) | (t >= 14.2 & t <= 16.5);

% cari bagian yg benar-benar ada suara (bukan jeda antar kata) pakai moving RMS 50 ms di sinyal clean
env_clean = sqrt(movmean(clean.^2, round(0.05 * Fs)));
bicara = (t >= 2.7 & t <= 13.8) & (env_clean > 0.008);

% hitung SNR sebelum & sesudah untuk White dan Pink (0 dB & 6 dB)
snr_nw0 = hitung_snr(nw_0, bicara, diam);
snr_ew0 = hitung_snr(ew_0, bicara, diam);

snr_nw6 = hitung_snr(nw_6, bicara, diam);
snr_ew6 = hitung_snr(ew_6, bicara, diam);

snr_np0 = hitung_snr(np_0, bicara, diam);
snr_ep0 = hitung_snr(ep_0, bicara, diam);

snr_np6 = hitung_snr(np_6, bicara, diam);
snr_ep6 = hitung_snr(ep_6, bicara, diam);

% untuk rekaman ambient (durasi 14.89 s), jeda diam ada di 0.3-1.4 s dan 13.5-14.6 s
t_amb = (0:length(n_amb)-1)' / Fs_amb;
diam_amb = (t_amb >= 0.3 & t_amb <= 1.4) | (t_amb >= 13.5 & t_amb <= 14.6);
env_amb = sqrt(movmean(n_amb.^2, round(0.05 * Fs_amb)));
rms_noise_amb = sqrt(mean(n_amb(diam_amb).^2));
bicara_amb = (t_amb >= 1.7 & t_amb <= 13.3) & (env_amb > 1.35 * rms_noise_amb);

snr_namb = hitung_snr(n_amb, bicara_amb, diam_amb);
snr_eamb = hitung_snr(e_amb, bicara_amb, diam_amb);

%% 4. Tampilkan Hasil SNR_imp di Command Window
fprintf('Hasil Perhitungan SNR_imp (Bagian D):\n');
fprintf('White 0 dB : SNR_noisy = %.2f dB | SNR_enhanced = %.2f dB | SNR_imp = %+.2f dB\n', snr_nw0, snr_ew0, snr_ew0 - snr_nw0);
fprintf('White 6 dB : SNR_noisy = %.2f dB | SNR_enhanced = %.2f dB | SNR_imp = %+.2f dB\n', snr_nw6, snr_ew6, snr_ew6 - snr_nw6);
fprintf('Pink  0 dB : SNR_noisy = %.2f dB | SNR_enhanced = %.2f dB | SNR_imp = %+.2f dB\n', snr_np0, snr_ep0, snr_ep0 - snr_np0);
fprintf('Pink  6 dB : SNR_noisy = %.2f dB | SNR_enhanced = %.2f dB | SNR_imp = %+.2f dB\n', snr_np6, snr_ep6, snr_ep6 - snr_np6);
fprintf('Ambient    : SNR_noisy = %.2f dB | SNR_enhanced = %.2f dB | SNR_imp = %+.2f dB\n', snr_namb, snr_eamb, snr_eamb - snr_namb);

% fungsi lokal buat hitung SNR dari segmen bicara dan segmen diam
function snr_dB = hitung_snr(sinyal, mask_bicara, mask_diam)
    P_noise = mean(sinyal(mask_diam).^2);                 % daya saat diam = daya noise
    P_total = mean(sinyal(mask_bicara).^2);               % daya saat bicara = speech + noise
    P_speech = max(P_total - P_noise, eps);               % daya speech murni (minimal eps biar gak negatif)
    snr_dB = 10 * log10(P_speech / (P_noise + eps));
end
