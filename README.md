# KAP Kolera Nelayan Pesisir

**Evaluasi Pengetahuan dan Sikap Nelayan tentang Kolera di Daerah Pesisir: Studi Deskriptif**

> Laode Muhammadin Matahana¹ & Lisa²  
> ¹RSUD Bahteramas | ²Universitas Halu Oleo, Kendari, Sulawesi Tenggara  
> *Journal of Health Science and Pharmacy (JHSP)* – April 2026

---

## Struktur Repositori

```
kap-kolera-nelayan-pesisir/
├── data/
│   └── data_KAP_kolera_nelayan.xlsx   ← Data primer (n=172)
├── R/
│   └── analisis_KAP_kolera_nelayan_v2.R  ← Script analisis utama
├── output/                             ← Gambar & tabel CSV (generated)
│   ├── Gambar1_Distribusi_Pengetahuan.png   ← Gambar 1 artikel
│   ├── Gambar_Tabel2_Pengetahuan.png        ← alias (embed di 02a)
│   ├── Gambar2_Item_Pengetahuan.png
│   ├── Gambar3_Distribusi_Sikap.png         ← Gambar 2 artikel
│   ├── Gambar_Tabel4_Sikap.png              ← alias (embed di 02a)
│   ├── Gambar4_BAB_di_Laut.png
│   ├── Gambar5_Pendidikan.png
│   └── tabel_*.csv
└── README.md
```

---

## Cara Penggunaan

### 1. Load data dari GitHub (otomatis)

```r
# Pastikan paket terinstall:
# install.packages(c("readxl","tidyverse","ggplot2","psych","httr"))

# Jalankan script (USE_GITHUB = TRUE secara default):
source("R/analisis_KAP_kolera_nelayan_v2.R")
```

### 2. Load data lokal (setelah clone)

```bash
git clone https://github.com/matahana/kap-kolera-nelayan-pesisir.git
cd kap-kolera-nelayan-pesisir
```

```r
# Di bagian konfigurasi script, ubah:
USE_GITHUB <- FALSE
LOCAL_FILE <- "data/data_KAP_kolera_nelayan.xlsx"

source("R/analisis_KAP_kolera_nelayan_v2.R")
```

---

## Struktur Data (`data_KAP_kolera_nelayan.xlsx`)

Sheet: **Data Entry** | N = 172 baris | 34 kolom

| Kolom | Variabel | Keterangan |
|-------|----------|------------|
| 1 | ID | Kode responden |
| 2 | Umur | Usia (tahun) |
| 3 | JK | Jenis kelamin (L/P) |
| 4 | Pendidikan | 1=Tdk sekolah, 2=SD, 3=SMP, 4=SMA, 5=PT |
| 5 | LamaKerja | Lama bekerja sebagai nelayan (tahun) |
| 6 | JenisKegiatan | 1=Nelayan tangkap, 2=Budidaya, 3=Pengolah ikan, 4=Lainnya |
| 7 | KepPerahu | 1=Milik sendiri, 2=Sewa/bagi hasil, 3=Buruh nelayan |
| 8 | AirRumah | 1=PDAM, 2=Sumur, 3=Air hujan, 4=Air sungai, 5=Air kemasan |
| 9 | AirLaut | 1=Air kemasan, 2=Air dimasak/termos, 3=Air sungai/laut, 4=Lainnya |
| 10 | BABLaut | 1=Langsung ke laut, 2=Ember/plastik, 3=Toilet perahu, 4=Lainnya |
| 11–20 | P1–P10 | Item pengetahuan (Benar=1, Salah/TT=0) |
| 21 | Total_P | Total skor pengetahuan (Excel) |
| 22 | Kategori_P | Kategori pengetahuan (Excel) |
| 23–32 | S1–S10 | Item sikap (Likert 1–5; **S3 & S6 unfavorable**) |
| 33 | Total_S | Total skor sikap (Excel) |
| 34 | Kategori_S | Kategori sikap (Excel) |

> **Catatan:** Kolom Total_P, Kategori_P, Total_S, dan Kategori_S dari Excel **tidak digunakan** dalam analisis R.  
> Script menghitung ulang skor dengan koreksi data entry dan *reverse scoring* yang tepat.

---

## Koreksi Data Entry

| ID | Kolom | Nilai Salah | Koreksi |
|----|-------|-------------|---------|
| 66 | S3 | 33 | 3 |
| 80 | S6 | 34 | 4 |

---

## Instrumen Kuesioner

Dikembangkan berdasarkan:
- WHO/SSHAP Cholera Questions Bank (2023)
- Oyugi et al. (2020) – Kenya KAP Study

**Kategorisasi Pengetahuan** (skor 0–10):  
Baik ≥8 | Cukup 6–7 | Kurang 0–5

**Kategorisasi Sikap** (skor 10–50, setelah *reverse scoring* S3 & S6):  
Positif 38–50 | Netral 24–37 | Negatif 10–23

---

## Hasil Utama

| Variabel | n | % |
|----------|---|---|
| **Pengetahuan Kurang** | 77 | 44,8% |
| **Pengetahuan Cukup** | 65 | 37,8% |
| **Pengetahuan Baik** | 30 | 17,4% |
| **Sikap Negatif** | 11 | 6,4% |
| **Sikap Netral** | 111 | 64,5% |
| **Sikap Positif** | 50 | 29,1% |
| **BAB langsung ke laut** | 160 | 93,0% |

Rerata skor pengetahuan: **5,95 ± 2,01** | Rerata skor sikap: **33,83 ± 6,24**

---

## Lisensi

Data dan kode ini dibagikan untuk keperluan akademik. Mohon sertakan sitasi artikel jika digunakan dalam publikasi lain.
