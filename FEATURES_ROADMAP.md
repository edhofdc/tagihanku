# 📋 Daftar Fitur & Roadmap TagihanKu

Dokumen ini berisi daftar fitur yang sudah diimplementasikan (Ready) dan ide fitur masa depan (Roadmap) untuk dikelola di Trello atau alat manajemen proyek lainnya.

---

## ✅ Fitur yang Sudah Ada (Ready for Trello "Done")

### 1. Manajemen Tagihan Inti (Core)
- **CRUD Tagihan**: Tambah, Edit, Hapus, dan Lihat detail tagihan.
- **Status Pembayaran**: Menandai tagihan sebagai "Lunas" atau "Belum Bayar".
- **Denda (Fines)**: Input otomatis denda saat membayar tagihan yang sudah lewat jatuh tempo.
- **Smart Add (Template Populer)**: Template siap pakai untuk layanan populer (PLN, Netflix, IndiHome, dll) yang mengisi kategori dan ikon secara otomatis.
- **Scan Bill (Simulated OCR)**: Simulasi deteksi data tagihan menggunakan teknologi OCR untuk pengisian otomatis.

### 2. Gamifikasi & Motivasi
- **Sistem Level & XP**: Pengguna mendapatkan poin (XP) setiap kali membayar tagihan tepat waktu untuk naik level.
- **Pencapaian (Badges)**: Koleksi lencana digital berdasarkan perilaku finansial pengguna (misal: "On-Time Payer").
- **Skor Finansial**: Perhitungan skor disiplin (0-100) berdasarkan riwayat pembayaran.

### 3. Manajemen Keuangan & Analisis
- **Budgeting (Anggaran)**: Menetapkan batas pengeluaran bulanan dengan progress bar pemantauan di dashboard.
- **Statistik Visual**: Grafik distribusi pengeluaran berdasarkan kategori.
- **Analisis Tren**: Perbandingan pengeluaran bulan ini vs bulan lalu (Naik/Turun/Stabil).
- **Detektor Langganan**: Mendeteksi tagihan berulang dan potensi pemborosan.

### 4. UI/UX & Keamanan
- **Multi-Bahasa (Lokalisasi)**: Dukungan penuh Bahasa Indonesia & English dengan file bahasa terpisah.
- **Dark Mode**: Tema gelap otomatis/manual untuk kenyamanan mata.
- **Mode Samaran (Hide Amount)**: Menyembunyikan nominal angka di dashboard untuk privasi di tempat umum.
- **Keamanan PIN (App Lock)**: Kunci aplikasi menggunakan 4 digit PIN yang disimpan secara lokal.
- **Navigasi Modern**: Struktur tab bar yang efisien (Home, Bills, Calendar, Statistics, Profile).

### 5. Data & Persistence
- **Offline First (Hive)**: Penyimpanan data lokal yang sangat cepat, tidak memerlukan koneksi internet untuk fungsi inti.

---

## 🚀 Ide Fitur Masa Depan (Roadmap for Trello "Backlog")

### 🛡️ Keamanan & Privasi
- [ ] **Biometric Lock**: Login menggunakan Sidik Jari atau Face ID.
- [ ] **Auto-Lock Timer**: Mengunci aplikasi secara otomatis setelah durasi tertentu tidak digunakan.

### 📊 Laporan & Utilitas
- [ ] **Export PDF/Excel**: Mengunduh rekap tagihan bulanan dalam format laporan profesional.
- [ ] **Lampiran Bukti Bayar**: Mengambil foto struk/screenshot transfer dan melampirkannya di tiap tagihan.
- [ ] **Multi-Currency**: Dukungan mata uang selain Rupiah (USD, SGD, dll).

### 🔔 Notifikasi & Pengingat
- [ ] **Local Notifications**: Pengingat otomatis di bilah notifikasi HP (H-3, H-1) meskipun aplikasi sedang ditutup.
- [ ] **Custom Notification Sound**: Suara unik saat ada tagihan yang mendekati jatuh tempo.

### 🤝 Sosial & Keluarga
- [ ] **Real Family Sync**: Sinkronisasi data keluarga secara real-time (memerlukan Firebase/Cloud di masa depan).
- [ ] **Split Bill**: Fitur untuk membagi satu tagihan dengan orang lain.

### 🎨 Estetika & Personalisasi
- [ ] **Custom Category Icons**: Memungkinkan pengguna mengunggah ikon sendiri untuk kategori kustom.
- [ ] **Onboarding Screen**: Layar perkenalan fitur saat pertama kali aplikasi diinstal.

---
*Dibuat oleh Asisten Kode Trae - April 2026*
