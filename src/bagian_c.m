clear; close all; clc;

%% 1. Parameter Filter dari Bagian A
Fs     = 16000;
f_low  = 80;
f_high = 3400;
Wn     = [f_low, f_high] / (Fs / 2);

%% 2. Bandingkan Orde Filter Butterworth (N = 2, 4, 6)
orders = [2, 4, 6];
colors = {'b', 'r', 'g'};

figure('Position', [100 100 900 650]);

for k = 1:length(orders)
  N = orders(k);
  [b, a] = butter(N, Wn, 'bandpass');
  [H, f] = freqz(b, a, 4096, Fs);

  % Plot Magnituda (dB)
  subplot(2, 1, 1); hold on;
  plot(f, 20*log10(abs(H) + eps), colors{k}, 'LineWidth', 1.3);

  % Plot Fasa (derajat)
  subplot(2, 1, 2); hold on;
  plot(f, unwrap(angle(H))*180/pi, colors{k}, 'LineWidth', 1.3);
end

% Rapikan subplot Magnituda
subplot(2, 1, 1); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnituda (dB)');
title('Respons Magnituda Bandpass Butterworth (80 - 3400 Hz)');
legend('N=2 (orde 4)', 'N=4 (orde 8)', 'N=6 (orde 12)');
ylim([-80 5]); xlim([0 Fs/2]);

% Rapikan subplot Fasa
subplot(2, 1, 2); grid on;
xlabel('Frequency (Hz)'); ylabel('Fasa (derajat)');
title('Respons Fasa Bandpass Butterworth');
legend('N=2 (orde 4)', 'N=4 (orde 8)', 'N=6 (orde 12)');
xlim([0 Fs/2]);

%% 3. Simpan Grafik Respons Frekuensi Filter
script_dir   = fileparts(mfilename('fullpath'));
noisy_dir    = fullfile(script_dir, '..', 'audio', 'noisy');
enhanced_dir = fullfile(script_dir, '..', 'audio', 'enhanced');
fig_dir      = fullfile(script_dir, '..', 'figures');

saveas(gcf, fullfile(fig_dir, 'partC_1_filter_response.png'));

%% 4. Rancang Filter Pilihan (N = 4 -> orde bandpass = 8)
N_pilih = 4;
[b, a] = butter(N_pilih, Wn, 'bandpass');

%% 5. Baca Sinyal Noisy & Terapkan Filter
[nw_0, Fs]      = audioread(fullfile(noisy_dir, 'noisy_speech_white_0dB.wav'));
[np_0, ~]       = audioread(fullfile(noisy_dir, 'noisy_speech_pink_0dB.wav'));
[nw_6, ~]       = audioread(fullfile(noisy_dir, 'noisy_speech_white_6dB.wav'));
[np_6, ~]       = audioread(fullfile(noisy_dir, 'noisy_speech_pink_6dB.wav'));
[n_amb, Fs_amb] = audioread(fullfile(noisy_dir, 'noisy_speech_ambient.wav'));

% Terapkan bandpass filter
enhanced_white_0 = filter(b, a, nw_0);
enhanced_pink_0  = filter(b, a, np_0);
enhanced_white_6 = filter(b, a, nw_6);
enhanced_pink_6  = filter(b, a, np_6);
enhanced_ambient = filter(b, a, n_amb);

% Simpan ke audio/enhanced/
audiowrite(fullfile(enhanced_dir, 'enhanced_speech_white_0dB.wav'), enhanced_white_0, Fs);
audiowrite(fullfile(enhanced_dir, 'enhanced_speech_pink_0dB.wav'),  enhanced_pink_0,  Fs);
audiowrite(fullfile(enhanced_dir, 'enhanced_speech_white_6dB.wav'), enhanced_white_6, Fs);
audiowrite(fullfile(enhanced_dir, 'enhanced_speech_pink_6dB.wav'),  enhanced_pink_6,  Fs);
audiowrite(fullfile(enhanced_dir, 'enhanced_speech_ambient.wav'),   enhanced_ambient, Fs_amb);

%% 6. Plot Domain Waktu & Spektrogram Sinyal Hasil Filter
t     = (0:length(enhanced_white_0)-1) / Fs;
t_amb = (0:length(enhanced_ambient)-1) / Fs_amb;

fig2 = figure('Position', [100 100 900 700]);
subplot(3,1,1); plot(t, enhanced_white_0); grid on;
title('Enhanced Speech - White Noise (SNR awal 0 dB)'); ylabel('Amplituda');

subplot(3,1,2); plot(t, enhanced_pink_0); grid on;
title('Enhanced Speech - Pink Noise (SNR awal 0 dB)'); ylabel('Amplituda');

subplot(3,1,3); plot(t_amb, enhanced_ambient); grid on;
title('Enhanced Speech - Ambient Noise'); xlabel('Waktu (s)'); ylabel('Amplituda');
saveas(fig2, fullfile(fig_dir, 'partC_2_enhanced_time_domain.png'));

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
saveas(fig3, fullfile(fig_dir, 'partC_3_enhanced_spectrogram.png'));

fprintf('Bagian C selesai! Semua audio enhanced dan plot tersimpan.\n');

