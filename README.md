# Identifikasi sistem dua tangki dengan ARX dan NARX

Proyek ini membandingkan respons simulasi ARX [5 1 3], NARX wavelet 8, dan NARX wavelet 8 dengan regresor kuadrat pada dataset contoh `twotankdata.mat`. Kode telah digunakan untuk menghasilkan hasil laporan di MATLAB R2025b Update 4 dengan System Identification Toolbox.

## Menjalankan analisis

Buka folder repositori sebagai Current Folder di MATLAB. Jalankan perintah berikut dari Command Window.

```matlab
which twotankdata.mat
hasil = identifikasi_dua_tangki;
```

Dataset disediakan oleh System Identification Toolbox. Untuk menyimpan keluaran ke folder tersendiri, masukkan nama folder saat memanggil fungsi.

```matlab
hasil = identifikasi_dua_tangki(fullfile(pwd, 'hasil_R2025b'));
```

## Pembagian data dan evaluasi

Periode sampling adalah 0,2 detik. Sampel 1–1000 digunakan untuk mengestimasi parameter, 1001–2000 untuk Validasi 1, dan 2001–3000 untuk Validasi 2. Ketiga model memakai konfigurasi lag dasar [5 1 3] dari contoh MathWorks. Contoh tersebut menggunakan Validasi 1 saat memilih orde, sehingga Validasi 2 memberikan pemeriksaan yang lebih independen terhadap pemilihan orde.

Fitting persentase dihitung dengan `compare` pada horizon simulasi `Inf` dan penanganan kondisi awal bawaan. RMSE dihitung dalam meter dari selisih respons simulasi dan keluaran acuan pada blok yang sama.

## Hasil eksekusi MATLAB R2025b

| Blok | ARX | NARX wavelet 8 | NARX wavelet 8 + kuadrat |
| --- | ---: | ---: | ---: |
| Estimasi | 54,740% | 80,619% | 87,655% |
| Validasi 1 | 49,969% | 79,028% | 86,000% |
| Validasi 2 | 65,634% | 89,666% | 59,429% |

Angka di atas ditranskripsi dari hasil eksekusi pada MATLAB R2025b. File `fitting_rujukan_mathworks.csv` berisi angka dari grafik dokumentasi MathWorks. Tabel `cek_terhadap_rujukan.csv` yang dibuat ketika fungsi dijalankan menunjukkan selisih hasil eksekusi dengan rujukan.

## Keluaran fungsi

| File | Isi |
| --- | --- |
| `metrik_replikasi.csv` | Fitting, selisih fitting terhadap ARX, dan RMSE |
| `cek_terhadap_rujukan.csv` | Fitting hasil eksekusi, nilai rujukan, dan selisih keduanya |
| `respons_*.csv` dan `respons_*.png` | Masukan, keluaran acuan, dan respons simulasi untuk setiap blok |
| `koefisien_ARX_A.csv` dan `koefisien_ARX_B.csv` | Koefisien polinomial ARX |
| `parameter_NARX_*.csv` | Vektor parameter hasil `getpvec` |
| `model_dua_tangki.mat` | Objek ARX dan kedua model NARX |
| `residu_validasi_1.fig` | Plot analisis residu Validasi 1 |

Untuk meninjau parameter terstruktur, buka objek model yang dihasilkan.

```matlab
M = load(fullfile(pwd, 'hasil', 'model_dua_tangki.mat'));
disp(M.mlin)
for mdl = {M.mw2, M.mw3}
    model = mdl{1};
    F = model.OutputFcn;
    disp(getreg(model))
    disp(F.LinearFcn)
    disp(F.Offset)
    disp(F.NonlinearFcn.Parameters)
    disp(model.Normalization)
end
```

## Referensi

- [MathWorks, tutorial identifikasi ARX nonlinier dan Hammerstein–Wiener](https://www.mathworks.com/help/ident/ug/two-tank-system-single-input-single-output-nonlinear-arx-and-hammerstein-wiener-models.html)
- [MathWorks, definisi fitting dan kondisi awal pada compare](https://www.mathworks.com/help/ident/ref/compare.html)
- [MathWorks, fungsi pemetaan idWaveletNetwork](https://www.mathworks.com/help/ident/ref/idwaveletnetwork.html)
