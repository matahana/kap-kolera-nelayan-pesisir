# ============================================================
# SCRIPT R v2.1: ANALISIS DESKRIPTIF KAP KOLERA NELAYAN PESISIR
# ============================================================
# Judul  : Evaluasi Pengetahuan dan Sikap Nelayan tentang
#          Kolera di Daerah Pesisir: Studi Deskriptif
# Penulis: Laode Muhammadin Matahana & Lisa
# Afil.  : RSUD Bahteramas & Universitas Halu Oleo
# Tanggal: April 2026
# Repo   : https://github.com/matahana/kap-kolera-nelayan-pesisir
# ============================================================
# PERUBAHAN v2:
#   - Data sumber: template_kuesioner_kategori_otomatis 2.xlsx
#   - Ditambahkan 7 variabel identitas baru (Section A kuesioner):
#     Pendidikan, Lama Kerja, Jenis Kegiatan, Kepemilikan Perahu,
#     Sumber Air Rumah, Sumber Air Laut, Tempat BAB di Laut
#   - Reverse scoring item sikap S3 & S6 (unfavorable items)
#   - Gambar baru: distribusi sikap, pendidikan, BAB di laut
#   - Opsi load data dari GitHub (URL) atau lokal
# PERUBAHAN v2.1 (sesuai Artikel 02a):
#   - Tabel 2 (distribusi pengetahuan) → Gambar 1 dalam artikel
#   - Tabel 4 (distribusi sikap) → Gambar 2 dalam artikel
#   - Tabel 3 per-item pengetahuan dipertahankan sebagai Tabel 2
#   - g1 & g3 disimpan ganda: nama lama + nama artikel 02a
#     (Gambar_Tabel2_Pengetahuan.png & Gambar_Tabel4_Sikap.png)
# ============================================================

# ---- PACKAGE INSTALLATION (jalankan sekali) ----------------
# install.packages(c("readxl", "tidyverse", "ggplot2", "scales",
#                    "psych", "knitr", "kableExtra", "httr",
#                    "patchwork", "gtsummary"))

# ---- LOAD PACKAGES -----------------------------------------
library(readxl)
library(tidyverse)
library(ggplot2)
library(scales)
library(psych)

# ============================================================
# 0. KONFIGURASI: PILIH MODE LOAD DATA
# ============================================================
# Ganti USE_GITHUB = TRUE untuk load dari GitHub (butuh internet)
# Ganti USE_GITHUB = FALSE untuk load dari lokal
USE_GITHUB <- TRUE

GITHUB_RAW <- paste0(
  "https://raw.githubusercontent.com/",
  "matahana/kap-kolera-nelayan-pesisir/main/",
  "data/data_KAP_kolera_nelayan.xlsx"
)

# Lokasi file lokal (ubah sesuai path Anda)
LOCAL_FILE <- "data/data_KAP_kolera_nelayan.xlsx"

# Folder output (gambar & CSV)
OUTPUT_DIR <- "output"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR, recursive = TRUE)

# ============================================================
# 1. IMPORT DATA
# ============================================================
cat("=== IMPORT DATA ===\n")

if (USE_GITHUB) {
  cat("Loading data dari GitHub...\n")
  library(httr)
  tmp <- tempfile(fileext = ".xlsx")
  resp <- GET(GITHUB_RAW, write_disk(tmp, overwrite = TRUE),
              timeout(60))
  if (http_error(resp)) stop("Gagal download dari GitHub. Coba USE_GITHUB = FALSE.")
  data_raw <- read_excel(tmp, sheet = "Data Entry", col_names = TRUE)
  cat("Berhasil load dari:", GITHUB_RAW, "\n")
} else {
  cat("Loading data lokal:", LOCAL_FILE, "\n")
  data_raw <- read_excel(LOCAL_FILE, sheet = "Data Entry", col_names = TRUE)
}

# ---- Rename kolom sesuai struktur kuesioner v1.0 -----------
# Baris 1 Excel = header angka (1..34); gunakan row ke-2 sebagai data
# Struktur kolom (34 kolom):
#   1  = ID (Kode Responden)
#   2  = Umur
#   3  = JK (L/P)
#   4  = Pendidikan (1=Tdk sekolah, 2=SD, 3=SMP, 4=SMA, 5=PT)
#   5  = LamaKerja (tahun)
#   6  = JenisKegiatan (1=Nelayan tangkap, 2=Budidaya,
#                       3=Pengolah ikan, 4=Lainnya)
#   7  = KepPerahu (1=Milik sendiri, 2=Sewa/bagi hasil, 3=Buruh)
#   8  = AirRumah (1=PDAM, 2=Sumur, 3=Air hujan,
#                  4=Air sungai, 5=Air kemasan)
#   9  = AirLaut (1=Air kemasan, 2=Air dimasak/termos,
#                 3=Air sungai/laut, 4=Lainnya)
#  10  = BABLaut (1=Langsung ke laut, 2=Ember/plastik,
#                 3=Toilet perahu, 4=Lainnya)
#  11-20 = P1..P10 (Pengetahuan; Benar=1, Salah/TT=0)
#  21  = Total_P (dihitung Excel – DIABAIKAN, dihitung ulang)
#  22  = Kategori_P (dari Excel – DIABAIKAN, dikategorikan ulang)
#  23-32 = S1..S10 (Sikap; Likert 1-5)
#         *S3 (col 25) & S6 (col 28) = ITEM UNFAVORABLE → reverse
#  33  = Total_S (dihitung Excel – DIABAIKAN)
#  34  = Kategori_S (dari Excel – DIABAIKAN)

colnames(data_raw) <- c(
  "ID", "Umur", "JK",
  "Pendidikan", "LamaKerja",
  "JenisKegiatan", "KepPerahu",
  "AirRumah", "AirLaut", "BABLaut",
  paste0("P", 1:10),
  "Total_P_excel", "Kat_P_excel",
  paste0("S", 1:10),
  "Total_S_excel", "Kat_S_excel"
)

# Hapus baris kosong
data <- data_raw %>% filter(!is.na(ID))
cat("Total baris terimpor:", nrow(data), "\n\n")

# ============================================================
# 2. KOREKSI DATA ENTRY ERRORS
# ============================================================
# ID 66: S3 = 33 (harusnya 3) → nilai Likert 1-5
# ID 80: S6 = 34 (harusnya 4) → nilai Likert 1-5
data <- data %>%
  mutate(
    S3 = if_else(ID == 66 & S3 == 33, 3, S3),
    S6 = if_else(ID == 80 & S6 == 34, 4, S6)
  )
cat("Koreksi data entry: ID 66 S3=33→3 | ID 80 S6=34→4\n\n")

# ============================================================
# 3. REKALKUASI SKOR (dengan reverse scoring S3 & S6)
# ============================================================
# Pengetahuan: Benar=1, Salah/TT=0 (P1-P10)
# Sikap: favorable items STS=1..SS=5
#        UNFAVORABLE S3 & S6: STS=5..SS=1 (dibalik: 6 - nilai asli)

data <- data %>%
  mutate(
    # --- Skor Pengetahuan ---
    Skor_Pengetahuan = rowSums(select(., P1:P10), na.rm = TRUE),

    # --- Skor Sikap (dengan reverse scoring) ---
    S3_r = 6 - S3,   # reverse item S3
    S6_r = 6 - S6,   # reverse item S6
    Skor_Sikap = S1 + S2 + S3_r + S4 + S5 + S6_r +
                 S7 + S8 + S9 + S10
  )

# ============================================================
# 4. KATEGORISASI & LABEL VARIABEL
# ============================================================
data <- data %>%
  mutate(
    # ----- Pengetahuan: Baik 8-10 | Cukup 6-7 | Kurang 0-5 -----
    Kat_Pengetahuan = case_when(
      Skor_Pengetahuan >= 8 ~ "Baik",
      Skor_Pengetahuan >= 6 ~ "Cukup",
      TRUE                  ~ "Kurang"
    ) %>% factor(levels = c("Kurang", "Cukup", "Baik")),

    # ----- Sikap: Positif 38-50 | Netral 24-37 | Negatif 10-23 -----
    Kat_Sikap = case_when(
      Skor_Sikap >= 38 ~ "Positif",
      Skor_Sikap >= 24 ~ "Netral",
      TRUE             ~ "Negatif"
    ) %>% factor(levels = c("Negatif", "Netral", "Positif")),

    # ----- Jenis Kelamin -----
    JK_label = case_when(
      toupper(trimws(JK)) == "L" ~ "Laki-laki",
      toupper(trimws(JK)) == "P" ~ "Perempuan",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Laki-laki", "Perempuan")),

    # ----- Kelompok Umur -----
    Kel_Umur = case_when(
      Umur < 30 ~ "< 30 tahun",
      Umur < 40 ~ "30-39 tahun",
      Umur < 50 ~ "40-49 tahun",
      Umur < 60 ~ "50-59 tahun",
      TRUE      ~ ">= 60 tahun"
    ) %>% factor(levels = c("< 30 tahun","30-39 tahun",
                             "40-49 tahun","50-59 tahun",">= 60 tahun")),

    # ----- Pendidikan -----
    Pend_label = case_when(
      Pendidikan == 1 ~ "Tidak sekolah",
      Pendidikan == 2 ~ "SD",
      Pendidikan == 3 ~ "SMP",
      Pendidikan == 4 ~ "SMA",
      Pendidikan == 5 ~ "Perguruan Tinggi",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Tidak sekolah","SD","SMP","SMA","Perguruan Tinggi")),

    # ----- Lama Kerja (kelompok) -----
    Kel_LamaKerja = case_when(
      LamaKerja <  5 ~ "< 5 tahun",
      LamaKerja < 15 ~ "5-14 tahun",
      LamaKerja < 25 ~ "15-24 tahun",
      TRUE           ~ ">= 25 tahun"
    ) %>% factor(levels = c("< 5 tahun","5-14 tahun",
                             "15-24 tahun",">= 25 tahun")),

    # ----- Jenis Kegiatan -----
    JenKeg_label = case_when(
      JenisKegiatan == 1 ~ "Nelayan tangkap",
      JenisKegiatan == 2 ~ "Budidaya",
      JenisKegiatan == 3 ~ "Pengolah ikan",
      JenisKegiatan == 4 ~ "Lainnya",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Nelayan tangkap","Budidaya",
                             "Pengolah ikan","Lainnya")),

    # ----- Kepemilikan Perahu -----
    KepPrh_label = case_when(
      KepPerahu == 1 ~ "Milik sendiri",
      KepPerahu == 2 ~ "Sewa/bagi hasil",
      KepPerahu == 3 ~ "Buruh nelayan",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Milik sendiri","Sewa/bagi hasil","Buruh nelayan")),

    # ----- Sumber Air di Rumah -----
    AirRmh_label = case_when(
      AirRumah == 1 ~ "PDAM",
      AirRumah == 2 ~ "Sumur",
      AirRumah == 3 ~ "Air hujan",
      AirRumah == 4 ~ "Air sungai",
      AirRumah == 5 ~ "Air kemasan",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("PDAM","Sumur","Air hujan",
                             "Air sungai","Air kemasan")),

    # ----- Sumber Air di Laut -----
    AirLt_label = case_when(
      AirLaut == 1 ~ "Air kemasan",
      AirLaut == 2 ~ "Air dimasak/termos",
      AirLaut == 3 ~ "Air sungai/laut",
      AirLaut == 4 ~ "Lainnya",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Air dimasak/termos","Air kemasan",
                             "Air sungai/laut","Lainnya")),

    # ----- Tempat BAB di Laut -----
    BAB_label = case_when(
      BABLaut == 1 ~ "Langsung ke laut",
      BABLaut == 2 ~ "Ember/plastik",
      BABLaut == 3 ~ "Toilet perahu",
      BABLaut == 4 ~ "Lainnya",
      TRUE ~ NA_character_
    ) %>% factor(levels = c("Langsung ke laut","Ember/plastik",
                             "Toilet perahu","Lainnya"))
  )

n_total <- nrow(data)
cat(sprintf("N total dianalisis: %d\n\n", n_total))

# ============================================================
# FUNGSI BANTU: tabel frekuensi + persentase
# ============================================================
freq_tab <- function(var, label = deparse(substitute(var))) {
  data %>%
    count({{ var }}) %>%
    filter(!is.na({{ var }})) %>%
    mutate(
      Persen = round(n / n_total * 100, 1),
      Variabel = label
    ) %>%
    rename(Kategori = 1, Frekuensi = n)
}

# ============================================================
# TABEL 1A: KARAKTERISTIK DEMOGRAFIS
# ============================================================
cat("===== TABEL 1A: KARAKTERISTIK DEMOGRAFIS =====\n")

tab_jk     <- freq_tab(JK_label,     "Jenis Kelamin")
tab_umur   <- freq_tab(Kel_Umur,     "Kelompok Umur")
tab_pend   <- freq_tab(Pend_label,   "Pendidikan")
tab_lama   <- freq_tab(Kel_LamaKerja,"Lama Kerja")

cat("\nJenis Kelamin:\n");    print(tab_jk[, c("Kategori","Frekuensi","Persen")])
cat("\nKelompok Umur:\n");    print(tab_umur[, c("Kategori","Frekuensi","Persen")])
cat("\nPendidikan Terakhir:\n"); print(tab_pend[, c("Kategori","Frekuensi","Persen")])
cat("\nLama Kerja Nelayan:\n");  print(tab_lama[, c("Kategori","Frekuensi","Persen")])

cat("\nStatistik Umur:\n")
umur_stat <- describe(data$Umur)
cat(sprintf("  Mean: %.1f | SD: %.1f | Min: %.0f | Max: %.0f | Median: %.0f\n",
            umur_stat$mean, umur_stat$sd, umur_stat$min,
            umur_stat$max, umur_stat$median))

cat("\nStatistik Lama Kerja (tahun):\n")
lama_stat <- describe(data$LamaKerja)
cat(sprintf("  Mean: %.1f | SD: %.1f | Min: %.0f | Max: %.0f | Median: %.0f\n",
            lama_stat$mean, lama_stat$sd, lama_stat$min,
            lama_stat$max, lama_stat$median))

# ============================================================
# TABEL 1B: KARAKTERISTIK PEKERJAAN & SANITASI
# ============================================================
cat("\n===== TABEL 1B: PEKERJAAN & SANITASI =====\n")

tab_jenkeg  <- freq_tab(JenKeg_label,  "Jenis Kegiatan")
tab_kepprh  <- freq_tab(KepPrh_label,  "Kepemilikan Perahu")
tab_airrmh  <- freq_tab(AirRmh_label,  "Sumber Air Rumah")
tab_airlaut <- freq_tab(AirLt_label,   "Sumber Air di Laut")
tab_bab     <- freq_tab(BAB_label,     "Tempat BAB di Laut")

cat("\nJenis Kegiatan Utama:\n");  print(tab_jenkeg[, c("Kategori","Frekuensi","Persen")])
cat("\nKepemilikan Perahu:\n");    print(tab_kepprh[, c("Kategori","Frekuensi","Persen")])
cat("\nSumber Air di Rumah:\n");   print(tab_airrmh[, c("Kategori","Frekuensi","Persen")])
cat("\nSumber Air Minum di Laut:\n"); print(tab_airlaut[, c("Kategori","Frekuensi","Persen")])
cat("\nTempat Buang Air Besar di Laut:\n"); print(tab_bab[, c("Kategori","Frekuensi","Persen")])

# ============================================================
# TABEL 2: DISTRIBUSI PENGETAHUAN
# ============================================================
cat("\n===== TABEL 2: DISTRIBUSI PENGETAHUAN =====\n")

pen_tab <- data %>%
  count(Kat_Pengetahuan) %>%
  mutate(Persen = round(n / n_total * 100, 1)) %>%
  rename(Kategori = Kat_Pengetahuan, Frekuensi = n)
print(pen_tab)

pen_stat <- describe(data$Skor_Pengetahuan)
cat(sprintf("\nSkor Pengetahuan (0-10): Mean=%.2f | SD=%.2f | Min=%.0f | Max=%.0f | Median=%.1f\n",
            pen_stat$mean, pen_stat$sd, pen_stat$min,
            pen_stat$max, pen_stat$median))

# ============================================================
# TABEL 3: JAWABAN BENAR PER ITEM PENGETAHUAN
# ============================================================
cat("\n===== TABEL 3: JAWABAN BENAR PER ITEM =====\n")

item_labels <- c(
  P1  = "[Sub-1] Kolera disebabkan Vibrio cholerae di air tercemar",
  P2  = "[Sub-1] Penularan melalui air minum terkontaminasi tinja",
  P3  = "[Sub-1] Ikan/hasil laut mentah dari perairan tercemar = penularan",
  P4  = "[Sub-1*] Air laut tercemar DAPAT menularkan kolera (kunci: SALAH)",
  P5  = "[Sub-1*] Kolera TIDAK menular via kontak kulit (kunci: SALAH)",
  P6  = "[Sub-2] Gejala utama: diare cair seperti air cucian beras",
  P7  = "[Sub-2] Kolera dapat menyebabkan kematian dalam hitungan jam",
  P8  = "[Sub-2*] Penderita kolera TIDAK selalu demam tinggi (kunci: SALAH)",
  P9  = "[Sub-3] Merebus air minum membunuh Vibrio cholerae",
  P10 = "[Sub-3] Cuci tangan dengan sabun dapat mencegah kolera"
)

item_results <- data %>%
  select(P1:P10) %>%
  summarise(across(everything(), ~ sum(.x, na.rm = TRUE))) %>%
  pivot_longer(everything(), names_to = "Item", values_to = "Benar") %>%
  mutate(
    Persen     = round(Benar / n_total * 100, 1),
    Keterangan = item_labels[Item],
    Sub_domain = case_when(
      Item %in% c("P1","P2","P3","P4","P5") ~ "Penyebab & Penularan",
      Item %in% c("P6","P7","P8")           ~ "Gejala & Bahaya",
      TRUE                                  ~ "Pencegahan & Penanganan"
    )
  ) %>%
  arrange(Sub_domain, Item)

print(item_results %>% select(Item, Benar, Persen, Keterangan))

# ============================================================
# TABEL 4: DISTRIBUSI SIKAP
# ============================================================
cat("\n===== TABEL 4: DISTRIBUSI SIKAP =====\n")

sikap_tab <- data %>%
  count(Kat_Sikap) %>%
  mutate(Persen = round(n / n_total * 100, 1)) %>%
  rename(Kategori = Kat_Sikap, Frekuensi = n)
print(sikap_tab)

sikap_stat <- describe(data$Skor_Sikap)
cat(sprintf("\nSkor Sikap (10-50): Mean=%.2f | SD=%.2f | Min=%.0f | Max=%.0f | Median=%.1f\n",
            sikap_stat$mean, sikap_stat$sd, sikap_stat$min,
            sikap_stat$max, sikap_stat$median))

# ---- Skor rata-rata per item sikap -------------------------
cat("\nRerata skor per item sikap (setelah reverse scoring S3, S6):\n")
sikap_items <- data %>%
  mutate(S3 = S3_r, S6 = S6_r) %>%   # gunakan nilai reversed
  select(S1:S10) %>%
  summarise(across(everything(), ~ round(mean(.x, na.rm = TRUE), 2)))
print(t(sikap_items))

# ============================================================
# GAMBAR 1: DISTRIBUSI KATEGORI PENGETAHUAN
# ============================================================
pen_plot_data <- data %>%
  count(Kat_Pengetahuan) %>%
  mutate(
    Persen = n / n_total * 100,
    Label  = paste0(n, "\n(", round(Persen, 1), "%)")
  )

g1 <- ggplot(pen_plot_data,
             aes(x = Kat_Pengetahuan, y = Persen, fill = Kat_Pengetahuan)) +
  geom_col(width = 0.6, color = "white", linewidth = 0.4) +
  geom_text(aes(label = Label), vjust = -0.4, size = 4, fontface = "bold") +
  scale_fill_manual(values = c(Kurang = "#E74C3C",
                                Cukup  = "#F39C12",
                                Baik   = "#27AE60")) +
  scale_y_continuous(limits = c(0, 58),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Distribusi Tingkat Pengetahuan Nelayan tentang Kolera",
    subtitle = paste0("N = ", n_total, " nelayan pesisir"),
    x = "Kategori Pengetahuan",
    y = "Persentase (%)",
    caption = "Baik \u226508, Cukup 6\u20137, Kurang \u22640\u20135 (skor max = 10)"
  ) +
  theme_classic(base_size = 13) +
  theme(legend.position = "none",
        plot.title    = element_text(face = "bold", size = 13),
        plot.subtitle = element_text(size = 11))

ggsave(file.path(OUTPUT_DIR, "Gambar1_Distribusi_Pengetahuan.png"),
       g1, width = 7, height = 5, dpi = 300)
# Alias untuk artikel 02a (Gambar 1 dalam naskah = bekas Tabel 2)
ggsave(file.path(OUTPUT_DIR, "Gambar_Tabel2_Pengetahuan.png"),
       g1, width = 7, height = 5, dpi = 300)
cat("\nGambar 1 disimpan (+ alias Gambar_Tabel2_Pengetahuan.png).\n")

# ============================================================
# GAMBAR 2: PERSENTASE BENAR PER ITEM (dikelompok sub-domain)
# ============================================================
item_plot <- item_results %>%
  mutate(
    Item_label = paste0(Item, ": ", str_wrap(
      str_remove(Keterangan, "\\[.*?\\] "), width = 45))
  )

g2 <- ggplot(item_plot,
             aes(x = reorder(Item, Persen), y = Persen, fill = Persen)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = paste0(Persen, "%")),
            hjust = -0.1, size = 3.4) +
  facet_grid(Sub_domain ~ ., scales = "free_y", space = "free") +
  coord_flip() +
  scale_fill_gradient(low = "#E74C3C", high = "#27AE60",
                      name = "% Benar") +
  scale_y_continuous(limits = c(0, 108),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Proporsi Jawaban Benar per Item Pengetahuan Kolera",
    subtitle = paste0("N = ", n_total, " | *item berbalik (kunci = Salah)"),
    x = NULL, y = "% Jawaban Benar"
  ) +
  theme_classic(base_size = 11) +
  theme(
    legend.position  = "right",
    plot.title       = element_text(face = "bold", size = 12),
    strip.background = element_rect(fill = "#D5E8F0", color = "grey60"),
    strip.text       = element_text(face = "bold", size = 10)
  )

ggsave(file.path(OUTPUT_DIR, "Gambar2_Item_Pengetahuan.png"),
       g2, width = 10, height = 7, dpi = 300)
cat("Gambar 2 disimpan.\n")

# ============================================================
# GAMBAR 3: DISTRIBUSI SIKAP
# ============================================================
sikap_plot_data <- data %>%
  count(Kat_Sikap) %>%
  mutate(
    Persen = n / n_total * 100,
    Label  = paste0(n, "\n(", round(Persen, 1), "%)")
  )

g3 <- ggplot(sikap_plot_data,
             aes(x = Kat_Sikap, y = Persen, fill = Kat_Sikap)) +
  geom_col(width = 0.6, color = "white", linewidth = 0.4) +
  geom_text(aes(label = Label), vjust = -0.4, size = 4, fontface = "bold") +
  scale_fill_manual(values = c(Negatif = "#E74C3C",
                                Netral  = "#F39C12",
                                Positif = "#27AE60")) +
  scale_y_continuous(limits = c(0, 75),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Distribusi Sikap Nelayan terhadap Pencegahan Kolera",
    subtitle = paste0("N = ", n_total,
                      " | Rerata skor: ",
                      round(mean(data$Skor_Sikap, na.rm = TRUE), 2),
                      " \u00B1 ",
                      round(sd(data$Skor_Sikap, na.rm = TRUE), 2),
                      " (max = 50)"),
    x = "Kategori Sikap",
    y = "Persentase (%)",
    caption = "Positif \u226538, Netral 24\u201337, Negatif 10\u201323 | Item S3 & S6 reverse scored"
  ) +
  theme_classic(base_size = 13) +
  theme(legend.position = "none",
        plot.title    = element_text(face = "bold", size = 13),
        plot.subtitle = element_text(size = 10))

ggsave(file.path(OUTPUT_DIR, "Gambar3_Distribusi_Sikap.png"),
       g3, width = 7, height = 5, dpi = 300)
# Alias untuk artikel 02a (Gambar 2 dalam naskah = bekas Tabel 4)
ggsave(file.path(OUTPUT_DIR, "Gambar_Tabel4_Sikap.png"),
       g3, width = 7, height = 5, dpi = 300)
cat("Gambar 3 disimpan (+ alias Gambar_Tabel4_Sikap.png).\n")

# ============================================================
# GAMBAR 4: VARIABEL RISIKO SANITASI (BAB di Laut)
# ============================================================
bab_plot <- data %>%
  count(BAB_label) %>%
  filter(!is.na(BAB_label)) %>%
  mutate(
    Persen = round(n / n_total * 100, 1),
    Label  = paste0(n, " (", Persen, "%)")
  )

g4 <- ggplot(bab_plot,
             aes(x = reorder(BAB_label, -n),
                 y = Persen, fill = BAB_label)) +
  geom_col(width = 0.55, color = "white") +
  geom_text(aes(label = Label), vjust = -0.5, size = 4, fontface = "bold") +
  scale_fill_manual(
    values = c("Langsung ke laut" = "#E74C3C",
               "Ember/plastik"   = "#E67E22",
               "Toilet perahu"   = "#27AE60",
               "Lainnya"         = "#95A5A6")
  ) +
  scale_y_continuous(limits = c(0, 100),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Perilaku Buang Air Besar Nelayan Saat di Laut",
    subtitle = paste0("N = ", n_total,
                      " | Faktor Risiko Penularan Kolera"),
    x = "Tempat BAB", y = "Persentase (%)",
    caption  = "Merah = risiko tinggi penularan V. cholerae ke perairan laut"
  ) +
  theme_classic(base_size = 13) +
  theme(legend.position = "none",
        plot.title      = element_text(face = "bold", size = 13),
        axis.text.x     = element_text(size = 11))

ggsave(file.path(OUTPUT_DIR, "Gambar4_BAB_di_Laut.png"),
       g4, width = 8, height = 5, dpi = 300)
cat("Gambar 4 disimpan.\n")

# ============================================================
# GAMBAR 5: PROFIL PENDIDIKAN RESPONDEN
# ============================================================
pend_plot <- data %>%
  count(Pend_label) %>%
  filter(!is.na(Pend_label)) %>%
  mutate(
    Persen = round(n / n_total * 100, 1),
    Label  = paste0(n, "\n(", Persen, "%)")
  )

g5 <- ggplot(pend_plot,
             aes(x = Pend_label, y = Persen, fill = Pend_label)) +
  geom_col(width = 0.6, color = "white") +
  geom_text(aes(label = Label), vjust = -0.4, size = 3.8, fontface = "bold") +
  scale_fill_brewer(palette = "Blues", direction = 1) +
  scale_y_continuous(limits = c(0, 50),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Distribusi Tingkat Pendidikan Responden Nelayan",
    subtitle = paste0("N = ", n_total),
    x = "Pendidikan Terakhir", y = "Persentase (%)"
  ) +
  theme_classic(base_size = 13) +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 13))

ggsave(file.path(OUTPUT_DIR, "Gambar5_Pendidikan.png"),
       g5, width = 7, height = 5, dpi = 300)
cat("Gambar 5 disimpan.\n")

# ============================================================
# EXPORT SEMUA TABEL KE CSV
# ============================================================
write.csv(tab_jk     %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1a_jk.csv"),          row.names = FALSE)
write.csv(tab_umur   %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1a_umur.csv"),         row.names = FALSE)
write.csv(tab_pend   %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1a_pendidikan.csv"),   row.names = FALSE)
write.csv(tab_lama   %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1a_lama_kerja.csv"),   row.names = FALSE)
write.csv(tab_jenkeg %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1b_jenis_kegiatan.csv"),row.names = FALSE)
write.csv(tab_kepprh %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1b_kep_perahu.csv"),   row.names = FALSE)
write.csv(tab_airrmh %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1b_air_rumah.csv"),    row.names = FALSE)
write.csv(tab_airlaut%> select(-Variabel), file.path(OUTPUT_DIR, "tabel_1b_air_laut.csv"),     row.names = FALSE)
write.csv(tab_bab    %>% select(-Variabel), file.path(OUTPUT_DIR, "tabel_1b_bab_laut.csv"),     row.names = FALSE)
write.csv(pen_tab,                          file.path(OUTPUT_DIR, "tabel_2_pengetahuan.csv"),   row.names = FALSE)
write.csv(item_results,                     file.path(OUTPUT_DIR, "tabel_3_item_detail.csv"),   row.names = FALSE)
write.csv(sikap_tab,                        file.path(OUTPUT_DIR, "tabel_4_sikap.csv"),         row.names = FALSE)

cat("\nSemua tabel CSV disimpan di folder:", OUTPUT_DIR, "\n")

# ============================================================
# RINGKASAN AKHIR UNTUK ARTIKEL
# ============================================================
cat("\n========== RINGKASAN UNTUK ARTIKEL 02a ==========\n")
cat(sprintf("Total responden: N = %d\n", n_total))
cat(sprintf("Gender: L=%d (%.1f%%), P=%d (%.1f%%)\n",
            sum(data$JK_label=="Laki-laki", na.rm=TRUE),
            mean(data$JK_label=="Laki-laki", na.rm=TRUE)*100,
            sum(data$JK_label=="Perempuan", na.rm=TRUE),
            mean(data$JK_label=="Perempuan", na.rm=TRUE)*100))
cat(sprintf("Umur: %.1f \u00B1 %.1f tahun (%d\u2013%d tahun)\n",
            mean(data$Umur), sd(data$Umur),
            min(data$Umur), max(data$Umur)))
cat(sprintf("Pendidikan SD: %d (%.1f%%)\n",
            sum(data$Pend_label=="SD", na.rm=TRUE),
            mean(data$Pend_label=="SD", na.rm=TRUE)*100))
cat(sprintf("BAB ke laut: %d (%.1f%%)\n",
            sum(data$BAB_label=="Langsung ke laut", na.rm=TRUE),
            mean(data$BAB_label=="Langsung ke laut", na.rm=TRUE)*100))

cat(sprintf("\nPENGETAHUAN:\n"))
for (lv in levels(data$Kat_Pengetahuan)) {
  cat(sprintf("  %-8s: %d (%.1f%%)\n",
              lv,
              sum(data$Kat_Pengetahuan==lv),
              mean(data$Kat_Pengetahuan==lv)*100))
}
cat(sprintf("  Mean skor: %.2f \u00B1 %.2f\n",
            mean(data$Skor_Pengetahuan), sd(data$Skor_Pengetahuan)))

cat(sprintf("\nSIKAP (setelah reverse scoring S3, S6):\n"))
for (lv in levels(data$Kat_Sikap)) {
  cat(sprintf("  %-8s: %d (%.1f%%)\n",
              lv,
              sum(data$Kat_Sikap==lv),
              mean(data$Kat_Sikap==lv)*100))
}
cat(sprintf("  Mean skor: %.2f \u00B1 %.2f\n",
            mean(data$Skor_Sikap), sd(data$Skor_Sikap)))
cat("=================================================\n")

cat("\n[SELESAI] Script v2.1 berhasil dijalankan.\n")
cat("Repo: https://github.com/matahana/kap-kolera-nelayan-pesisir\n")
