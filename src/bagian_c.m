% Tugas Besar EL 3010 Pengolahan Sinyal Digital
% Bagian C: Desain Bandpass Filter Butterworth dan terapkan ke sinyal noisy
% Akira Kenji Tanaya - 13224046

clear; close all; clc;

%% 1. Tentukan Cutoff Filter dari Hasil Bagian A
Fs = 16000;
f_low = 80;     % batas bawah sedikit di bawah pitch suara (~100 Hz) biar gak kepotong
f_high = 3400;  % batas atas standar speech, di atas ini mayoritas udah noise

% fungsi butter() butuh frekuensi ternormalisasi terhadap Nyquist (Fs/2 = 8000 Hz)
Wn = [f_low, f_high] / (Fs / 2);

%% 2. Bandingkan Pengaruh Orde Filter (N = 2, 4, 6)
% ingat: N di butter() itu orde prototype lowpass, jadi orde bandpass aktualnya = 2*N
orders = [2, 4, 6];
colors = {'b', 'r', 'g'};

fig1 = figure('Position', [100 100 900 650]);

for k = 1:length(orders)
    N = orders(k);
    [b, a] = butter(N, Wn, 'bandpass');   % b = pembilang, a = penyebut fungsi transfer H(z)
    [H, f] = freqz(b, a, 4096, Fs);       % hitung respons frekuensi di 4096 titik (0 - 8000 Hz)

    % plot magnituda dalam dB (0 dB artinya sinyal diloloskan penuh)
    subplot(2, 1, 1); hold on;
    plot(f, 20*log10(abs(H) + eps), colors{k}, 'LineWidth', 1.3);

    % plot fasa dalam derajat; unwrap() biar garis fasanya mulus gak lompat di +-180 deg
    subplot(2, 1, 2); hold on;
    plot(f, unwrap(angle(H))*180/pi, colors{k}, 'LineWidth', 1.3);
end

subplot(2, 1, 1); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnituda (dB)');
title('Respons Magnituda Bandpass Butterworth (80 - 3400 Hz)');
legend('N=2 (orde 4)', 'N=4 (orde 8)', 'N=6 (orde 12)');
ylim([-80 5]); xlim([0 Fs/2]);

subplot(2, 1, 2); grid on;
xlabel('Frequency (Hz)'); ylabel('Fasa (derajat)');
title('Respons Fasa Bandpass Butterworth');
legend('N=2 (orde 4)', 'N=4 (orde 8)', 'N=6 (orde 12)');
xlim([0 Fs/2]);

% simpan gambar respons filter ke folder figures
folder_src = fileparts(mfilename('fullpath'));
folder_noisy = fullfile(folder_src, '..', 'audio', 'noisy');
folder_enh = fullfile(folder_src, '..', 'audio', 'enhanced');
folder_fig = fullfile(folder_src, '..', 'figures');

saveas(fig1, fullfile(folder_fig, 'partC_1_filter_response.png'));

%% 3. Pilih Filter N = 4 (Orde Bandpass = 8) & Terapkan ke Sinyal Noisy
% N = 4 dipilih karena roll-off lebih tajam dari N = 2 tapi pergeseran fasa masih aman
N_pilih = 4;
[b, a] = butter(N_pilih, Wn, 'bandpass');

% baca semua sinyal noisy dari Bagian B
[nw_0, Fs] = audioread(fullfile(folder_noisy, 'noisy_speech_white_0dB.wav'));
[np_0, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_pink_0dB.wav'));
[nw_6, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_white_6dB.wav'));
[np_6, ~] = audioread(fullfile(folder_noisy, 'noisy_speech_pink_6dB.wav'));
[n_amb, Fs_amb] = audioread(fullfile(folder_noisy, 'noisy_speech_ambient.wav'));

% saring masing-masing sinyal pakai fungsi filter(b, a, sinyal)
enhanced_white_0 = filter(b, a, nw_0);
enhanced_pink_0 = filter(b, a, np_0);
enhanced_white_6 = filter(b, a, nw_6);
enhanced_pink_6 = filter(b, a, np_6);
enhanced_ambient = filter(b, a, n_amb);

% simpan hasilnya ke folder audio/enhanced
audiowrite(fullfile(folder_enh, 'enhanced_speech_white_0dB.wav'), enhanced_white_0, Fs);
audiowrite(fullfile(folder_enh, 'enhanced_speech_pink_0dB.wav'), enhanced_pink_0, Fs);
audiowrite(fullfile(folder_enh, 'enhanced_speech_white_6dB.wav'), enhanced_white_6, Fs);
audiowrite(fullfile(folder_enh, 'enhanced_speech_pink_6dB.wav'), enhanced_pink_6, Fs);
audiowrite(fullfile(folder_enh, 'enhanced_speech_ambient.wav'), enhanced_ambient, Fs_amb);

%% 4. Plot Domain Waktu & Spektrogram Sinyal Hasil Filter
t = (0:length(enhanced_white_0)-1) / Fs;
t_amb = (0:length(enhanced_ambient)-1) / Fs_amb;

fig2 = figure('Position', [100 100 900 700]);
subplot(3,1,1); plot(t, enhanced_white_0); grid on;
title('Enhanced Speech - White Noise (SNR awal 0 dB)'); ylabel('Amplituda');

subplot(3,1,2); plot(t, enhanced_pink_0); grid on;
title('Enhanced Speech - Pink Noise (SNR awal 0 dB)'); ylabel('Amplituda');

subplot(3,1,3); plot(t_amb, enhanced_ambient); grid on;
title('Enhanced Speech - Ambient Noise'); xlabel('Waktu (s)'); ylabel('Amplituda');
saveas(fig2, fullfile(folder_fig, 'partC_2_enhanced_time_domain.png'));

fig3 = figure('Position', [100 100 1000 750]);
subplot(3,1,1);
spectrogram(enhanced_white_0, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Enhanced Speech - White Noise (0 dB)');

subplot(3,1,2);
spectrogram(enhanced_pink_0, hamming(640), 320, 2048, Fs, 'yaxis');
title('Spektrogram Enhanced Speech - Pink Noise (0 dB)');

subplot(3,1,3);
spectrogram(enhanced_ambient, hamming(640), 320, 2048, Fs_amb, 'yaxis');
title('Spektrogram Enhanced Speech - Ambient Noise');
saveas(fig3, fullfile(folder_fig, 'partC_3_enhanced_spectrogram.png'));
