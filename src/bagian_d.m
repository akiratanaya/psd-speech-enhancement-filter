%% Bagian D: Performance Evaluation
% Tugas Besar EL 3010 Pengolahan Sinyal Digital 2026
%
% Skrip ini melakukan:
%   1. Plot perbandingan spektrogram noisy_speech_white vs enhanced_speech_white
%   2. Perhitungan SNR_noisy, SNR_enhanced, dan SNR_imp = SNR_enhanced - SNR_noisy
%      menggunakan segmen ada percakapan vs tidak ada percakapan (sesuai hint PDF)
%   3. Perbandingan kuantitatif untuk White (0 dB & 6 dB), Pink (0 dB & 6 dB), dan Ambient

clear; close all; clc;

%% 1. Baca Semua Sinyal yang Diperlukan
script_dir   = fileparts(mfilename('fullpath'));
raw_dir      = fullfile(script_dir, '..', 'audio', 'raw');
noisy_dir    = fullfile(script_dir, '..', 'audio', 'noisy');
enhanced_dir = fullfile(script_dir, '..', 'audio', 'enhanced');
fig_dir      = fullfile(script_dir, '..', 'figures');

[clean, Fs]      = audioread(fullfile(raw_dir,      'my_speech_clean.wav'));
[nw_0, ~]        = audioread(fullfile(noisy_dir,    'noisy_speech_white_0dB.wav'));
[ew_0, ~]        = audioread(fullfile(enhanced_dir, 'enhanced_speech_white_0dB.wav'));
[nw_6, ~]        = audioread(fullfile(noisy_dir,    'noisy_speech_white_6dB.wav'));
[ew_6, ~]        = audioread(fullfile(enhanced_dir, 'enhanced_speech_white_6dB.wav'));

[np_0, ~]        = audioread(fullfile(noisy_dir,    'noisy_speech_pink_0dB.wav'));
[ep_0, ~]        = audioread(fullfile(enhanced_dir, 'enhanced_speech_pink_0dB.wav'));
[np_6, ~]        = audioread(fullfile(noisy_dir,    'noisy_speech_pink_6dB.wav'));
[ep_6, ~]        = audioread(fullfile(enhanced_dir, 'enhanced_speech_pink_6dB.wav'));

[n_amb, Fs_amb]  = audioread(fullfile(noisy_dir,    'noisy_speech_ambient.wav'));
[e_amb, ~]       = audioread(fullfile(enhanced_dir, 'enhanced_speech_ambient.wav'));

clean = clean - mean(clean);
N = length(clean);
t = (0:N-1)' / Fs;

%% 2. Pemeriksaan Visual: Spektrogram noisy_speech_white vs enhanced_speech_white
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

saveas(fig1, fullfile(fig_dir, 'partD_1_spectrogram_white_0dB.png'));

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

saveas(fig2, fullfile(fig_dir, 'partD_2_spectrogram_white_6dB.png'));

%% 3. Perhitungan SNR_imp (Metode Segmen Percakapan vs Tidak Ada Percakapan)
% Segmen tidak ada percakapan (jeda diam): 0.6 - 2.5 s dan 14.2 - 16.5 s
% Segmen ada percakapan (aktif bicara)   : sampel pada 2.8 - 13.7 s dengan energi aktif
silence_mask = (t >= 0.6 & t <= 2.5) | (t >= 14.2 & t <= 16.5);

% Deteksi frame aktif bicara dari sinyal clean menggunakan moving RMS (window 50 ms)
win_rms = round(0.05 * Fs);
clean_env = sqrt(movmean(clean.^2, win_rms));
speech_mask = (t >= 2.7 & t <= 13.8) & (clean_env > 0.008);

% Fungsi hitung SNR berbasis daya segmen bicara vs segmen diam
calc_snr = @(sig, sp_m, si_m) deal_snr(sig, sp_m, si_m);

[snr_nw0, snr_ew0, imp_w0] = compare_snr(nw_0, ew_0, speech_mask, silence_mask);
[snr_nw6, snr_ew6, imp_w6] = compare_snr(nw_6, ew_6, speech_mask, silence_mask);
[snr_np0, snr_ep0, imp_p0] = compare_snr(np_0, ep_0, speech_mask, silence_mask);
[snr_np6, snr_ep6, imp_p6] = compare_snr(np_6, ep_6, speech_mask, silence_mask);

% Untuk ambient (durasi ~14.89 s): segmen diam 0.3-1.4 s & 13.5-14.6 s; bicara 1.8-13.2 s
t_amb = (0:length(n_amb)-1)' / Fs_amb;
amb_silence = (t_amb >= 0.3 & t_amb <= 1.4) | (t_amb >= 13.5 & t_amb <= 14.6);
amb_env = sqrt(movmean(n_amb.^2, round(0.05 * Fs_amb)));
amb_noise_rms = sqrt(mean(n_amb(amb_silence).^2));
amb_speech = (t_amb >= 1.7 & t_amb <= 13.3) & (amb_env > 1.35 * amb_noise_rms);

[snr_namb, snr_eamb, imp_amb] = compare_snr(n_amb, e_amb, amb_speech, amb_silence);

%% 4. Tampilkan Ringkasan Hasil SNR_imp
fprintf('=================================================================\n');
fprintf('          HASIL EVALUASI KUANTITATIF (BAGIAN D)                  \n');
fprintf('=================================================================\n');
fprintf('%-18s | %10s | %12s | %10s\n', 'Kasus Sinyal', 'SNR_noisy', 'SNR_enhanced', 'SNR_imp');
fprintf('-----------------------------------------------------------------\n');
fprintf('%-18s | %8.2f dB | %10.2f dB | %+8.2f dB\n', 'White Noise 0 dB', snr_nw0, snr_ew0, imp_w0);
fprintf('%-18s | %8.2f dB | %10.2f dB | %+8.2f dB\n', 'White Noise 6 dB', snr_nw6, snr_ew6, imp_w6);
fprintf('%-18s | %8.2f dB | %10.2f dB | %+8.2f dB\n', 'Pink Noise  0 dB', snr_np0, snr_ep0, imp_p0);
fprintf('%-18s | %8.2f dB | %10.2f dB | %+8.2f dB\n', 'Pink Noise  6 dB', snr_np6, snr_ep6, imp_p6);
fprintf('%-18s | %8.2f dB | %10.2f dB | %+8.2f dB\n', 'Ambient Noise',    snr_namb, snr_eamb, imp_amb);
fprintf('=================================================================\n');

%% Fungsi Pembantu Lokal
function snr_dB = deal_snr(sig, speech_mask, silence_mask)
    P_noise = mean(sig(silence_mask).^2);
    P_speech_plus_noise = mean(sig(speech_mask).^2);
    P_speech = max(P_speech_plus_noise - P_noise, eps);
    snr_dB = 10 * log10(P_speech / (P_noise + eps));
end

function [snr_before, snr_after, snr_imp] = compare_snr(sig_noisy, sig_enh, speech_mask, silence_mask)
    snr_before = deal_snr(sig_noisy, speech_mask, silence_mask);
    snr_after  = deal_snr(sig_enh,   speech_mask, silence_mask);
    snr_imp    = snr_after - snr_before;
end
