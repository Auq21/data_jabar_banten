# =====================================================================
# SOAL 2.1. MEMILIH CRS TERPROYEKSI
# =====================================================================

st_crs(batas)$input         # CRS asli -> "WGS 84"
st_bbox(batas)              # rentang koordinat (derajat): lihat xmin & xmax

crs_proj <- 32748
batas_utm <- st_transform(batas, crs_proj)

st_crs(batas_utm)$units     # hasil: "m"  -> sudah dalam meter
st_bbox(batas_utm)          # sekarang koordinat dalam meter

# Hitung luas tiap wilayah (dipakai di soal 4)
batas_utm$luas_km2 <- as.numeric(set_units(st_area(batas_utm), km^2))

# =====================================================================
# SOAL 2.2. CEK VALIDITAS GEOMETRI
# =====================================================================

# Cek yang Valid
valid_awal <- st_is_valid(batas_utm)
table(valid_awal, useNA = "ifany")

# Cek yang tidak valid dan n/a
n_tidak_valid <- sum(!valid_awal, na.rm = TRUE) + sum(is.na(valid_awal))
n_tidak_valid

# Alasan ketidakvalidan (namun akan kosong kalau semua udah valid)
st_is_valid(batas_utm, reason = TRUE)[!valid_awal]

# Perbaikan (tetap dijalankan sebagai pengaman)
batas_utm <- st_make_valid(batas_utm)
valid_akhir <- st_is_valid(batas_utm)
table(valid_akhir)
nrow(batas_utm)


# =====================================================================
# SOAL 3. ATTRIBUTE JOIN BERBASIS KODE WILAYAH
# =====================================================================

# (a) Tipe & format kode
class(batas_utm$kode_wil); head(batas_utm$kode_wil)
class(miskin$kode_wil);    head(miskin$kode_wil)

# (b) Kode ganda (jika tidak ada double tabel kosong 0 baris)
batas_utm %>% st_drop_geometry() %>% count(kode_wil) %>% filter(n > 1)
miskin %>% count(kode_wil) %>% filter(n > 1)

# (c) Baris tanpa pasangan, dicek DUA ARAH dengan anti_join()
#     anti_join(A, B) = baris di A yang kodenya TIDAK ADA di B
tanpa_peta <- anti_join(miskin, st_drop_geometry(batas_utm), by = "kode_wil")
tanpa_data <- anti_join(st_drop_geometry(batas_utm), miskin, by = "kode_wil")
tanpa_peta %>% select(kode_wil, nama_wilayah)
nrow(tanpa_data)