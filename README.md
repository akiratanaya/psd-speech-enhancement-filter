# Tugas Besar EL 3010 Pengolahan Sinyal Digital (2026)

**Judul:** Peningkatan Kualitas Suara Menggunakan Analisis Spektral dan Filter Digital

## Hasil

Bandpass Butterworth 80-3400 Hz (dipilih N = 4).

| Jenis noise | Peningkatan SNR |
| --- | --- |
| White (0 / 6 dB) | +3,63 / +3,67 dB |
| Pink (0 / 6 dB) | +3,60 / +3,61 dB |
| Ambient | +3,12 dB |

**Respons filter**

![Respons magnituda dan fasa filter Butterworth](figures/partC_1_filter_response.png)

**Spektrogram sebelum dan sesudah filter (white noise, SNR 0 dB)**

![Spektrogram sebelum dan sesudah filter](figures/partD_1_spectrogram_white_0dB.png)

---

## Struktur Folder

```text
.
├── audio/
│   ├── raw/          # Rekaman asli (speech bersih & speech dengan ambient noise)
│   ├── noisy/        # Sinyal campuran (white noise, pink noise, ambient)
│   └── enhanced/     # Sinyal hasil filtering
├── figures/          # Hasil plot (waktu, FFT, spektrogram, respons filter)
├── report/           # Draft dan file PDF laporan
├── src/              # Kode MATLAB (.m)
└── 1795146901584_1_Tugas-Besar-Sem-I-2627-rev (1).pdf
```

## Checklist Progress

### Bagian A: Data Acquisition & Baseline Analysis
- [x] Rekam suara *speech* bersih (kalimat perkenalan + jeda diam singkat di awal/akhir) — `Fs = 16000 Hz`, mono, 16-bit
- [x] Baca audio (`audioread`) dan plot domain waktu (waktu vs amplituda)
- [x] Hitung FFT dan plot spektrum magnituda (dB) dengan `fftshift`
- [x] Buat spektrogram (`spectrogram`) dengan variasi panjang/tipe window ($f_{\min} = 50\text{ Hz}$, overlap 50%)
- [x] Identifikasi rentang frekuensi suara ($f_{\text{low}} = 80\text{ Hz}$ dan $f_{\text{high}} = 3400\text{ Hz}$)

### Bagian B: Noise Generation & Signal Corruption
- [x] Generate *white noise* (`randn`) dan *pink noise* (`pinknoise`, Audio Toolbox) serta normalisasi daya
- [x] Campurkan noise ke *speech* pada SNR 0 dB dan 6 dB
- [x] Dengarkan (`soundsc`) dan catat perbedaan persepsi
- [x] Rekam ulang *speech* bersama noise ambient nyata (`my_speech_ambient.wav`, estimasi SNR ~5,7 dB)

### Bagian C: Filter Design & Implementation
- [x] Desain Bandpass Filter Butterworth (`butter`) berdasarkan $[80\text{ Hz}, 3400\text{ Hz}]$
- [x] Uji pengaruh orde filter ($N = 2, 4, 6$ → orde bandpass $4, 8, 12$; dipilih $N = 4$)
- [x] Plot respons frekuensi filter (magnituda & fasa) dengan `freqz`
- [x] Terapkan `filter` ke `noisy_speech_white`, `noisy_speech_pink`, dan `noisy_speech_ambient`

### Bagian D: Performance Evaluation
- [x] Plot perbandingan spektrogram `noisy_speech_white` vs `enhanced_speech_white` (`0 dB` & `6 dB`)
- [x] Evaluasi kualitas subjektif (audio bersih, noisy, dan hasil filter untuk ketiga jenis noise)
- [x] Hitung $\text{SNR}_{\text{imp}} = \text{SNR}_{\text{enhanced}} - \text{SNR}_{\text{noisy}}$ (White `+3,63 / +3,67 dB`, Pink `+3,60 / +3,61 dB`, Ambient `+3,12 dB`)

### Laporan & Pengumpulan
- [x] Pendahuluan
- [x] Metodologi (setup perekaman, $F_s$, durasi, penentuan $f_{\text{low}}$ & $f_{\text{high}}$)
- [x] Hasil dan Analisis (semua plot domain waktu, FFT, spektrogram, respons filter)
- [x] Diskusi (4 pertanyaan spesifikasi)
- [x] Kesimpulan
- [x] Lampiran: kode MATLAB (`.m`) lengkap dengan komentar
- [x] Lampiran: 7 file audio utama + data tambahan 6 dB
- [x] Export laporan PDF, video presentasi, & compress seluruh berkas ke `.zip` di `deliverables/`
