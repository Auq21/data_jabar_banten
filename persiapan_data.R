# LANGKAH 1. Persiapan
options(error = NULL)

library(sf)        # olah data spasial
library(dplyr)     # olah tabel (filter, join, dll.)
library(readxl)    # baca Excel
library(stringr)   # olah teks
library(osmdata)   # unduh data OpenStreetMap
library(units)     # konversi satuan (m2 -> km2)

dir.create("output", showWarnings = FALSE)   # buat folder untuk hasil


# LANGKAH 2. Baca Data

# --- Peta batas wilayah (GADM, seluruh Indonesia = 502 wilayah) ---
batas_indo <- st_read("data/gadm41_IDN_2.shp")

# Ambil Jawa Barat & Banten saja.
# Kolom CC_2 berisi kode BPS 4 digit. Dua digit pertama = kode provinsi:
#   32 = Jawa Barat, 36 = Banten
batas <- batas_indo %>%
  filter(str_sub(CC_2, 1, 2) %in% c("32", "36"),
         TYPE_2 != "Water Body") %>%
  select(kode_wil = CC_2, nama_peta = NAME_2, tipe = TYPE_2)

nrow(batas)                
plot(st_geometry(batas))    # cek bentuk wilayah

# --- Data atribut dari BPS (Excel) ---
miskin <- read_excel("data/Master_Data_Jabar_Banten_2026.xlsx") %>%
  rename(kode_wil = kode_bps)

nrow(miskin)            
names(miskin)



