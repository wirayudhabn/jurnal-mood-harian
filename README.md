# Mood Journal

**Mood Journal** adalah aplikasi mobile/desktop berbasis Flutter untuk mencatat suasana hati (*mood*) dan tingkat stres harian, memvisualisasikan tren emosional dalam bentuk grafik, serta memberikan analisis berbasis kecerdasan buatan (AI).

---

## ✨ Fitur Utama

* **Input Mood & Tingkat Stres:** Mencatat kondisi perasaan harian beserta kategori slot waktu (*TimeSlot*).
* **Riwayat Jurnal:** Melihat kembali seluruh daftar catatan mood yang telah tersimpan secara lokal.
* **Grafik Perkembangan Mood & Stres:** Visualisasi interaktif untuk memantau fluktuasi mood dan stres dari waktu ke waktu menggunakan `fl_chart`.
* **Analisis AI:** Mendapatkan wawasan dan ringkasan pola kesehatan emosional berdasarkan data jurnal pengguna.
* **Ekspor & Impor CSV:** Memudahkan pencadangan (*backup*) dan pemulihan data catatan mood melalui format file `.csv`.

---

## 📸 Tangkapan Layar (Screenshots)

*(Pastikan nama file gambar di bawah ini sesuai dengan file yang Anda simpan di dalam folder `docs/screenshots/`)*

| Halaman Input | Halaman Grafik | Halaman Analisis AI |
| :---: | :---: | :---: |
| ![Input Screen](docs/screenshots/input.png) | ![Chart Screen](docs/screenshots/chart.png) | ![AI Screen](docs/screenshots/ai.png) |

---

## 🚀 Cara Menjalankan Aplikasi

1. **Pastikan Flutter SDK sudah terpasang** di perangkat Anda. Cek dengan perintah:
   ```bash
   flutter doctor
   ```

2. **Clone repositori ini:**
   ```bash
   git clone https://github.com/USERNAME/NAMA-REPO.git
   cd NAMA-REPO
   ```

3. **Unduh seluruh dependensi/paket yang dibutuhkan:**
   ```bash
   flutter pub get
   ```

4. **Jalankan aplikasi** (disarankan menggunakan emulator Android, perangkat HP fisik, atau Windows desktop agar fitur penyimpanan lokal/CSV berjalan penuh):
   ```bash
   flutter run
   ```

*(Opsional)* Untuk menguji tampilan grafik dengan cepat, Anda dapat menyalin isi file `docs/contoh_data.csv` lalu menekan ikon **Import** (panah atas) pada tab **Riwayat** di dalam aplikasi.

---

## 🛠️ Paket & Dependensi Utama

* `provider` — Manajemen *state* aplikasi (`MoodProvider`).
* `path_provider` — Akses direktori penyimpanan lokal perangkat.
* `csv` — Pengolahan data ekspor dan impor format CSV.
* `fl_chart` — Pembuatan grafik visualisasi mood dan stres.
* `http` — Komunikasi jaringan untuk layanan analisis AI.

---

## 👥 Anggota Tim

* **Orang 1** — [Nama Lengkap / Username GitHub]
* **Orang 2** — [Nama Lengkap / Username GitHub]
* **Orang 3** — [Nama Lengkap / Username GitHub]