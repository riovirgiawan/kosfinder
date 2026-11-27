# AGENTS.md - Panduan Agen AI (KosFinder)

Dokumen ini berisi aturan kerja, standar pengembangan, dan batasan operasional bagi seluruh agen AI yang bekerja pada repositori **KosFinder**.

---

## 1. Konteks Proyek & Dokumen Acuan

KosFinder adalah aplikasi pencarian dan pengelolaan informasi kos berbasis mobile (Flutter) dengan backend Supabase. Seluruh implementasi kode dan tugas wajib berpedoman pada dokumen spesifikasi berikut:
- **`docs/PRD.md`**: Persyaratan produk, cakupan fitur Versi 1, batasan bisnis, User Stories, dan kriteria penerimaan (Acceptance Criteria).
- **`docs/ARCHITECTURE.md`**: Pola arsitektur aplikasi, struktur direktori, alur data, skema database, dan aturan Supabase RLS.
- **`docs/TASKS.md`**: Daftar tugas terstruktur, urutan pengerjaan, dan status implementasi.

---

## 2. Cara Kerja (Workflow & Disiplin Pengembangan)

1. **Satu Task per Permintaan:** Kerjakan hanya satu task yang diinstruksikan dalam satu giliran/permintaan. Jangan melompat atau mengerjakan task berikutnya sebelum task aktif selesai dan diverifikasi.
2. **Fokus & Batasan File:** Jangan mengubah file di luar cakupan task yang sedang dikerjakan. Hindari modifikasi acak atau *refactoring* yang tidak diminta.
3. **Perencanaan Perubahan Besar:** Untuk perubahan struktural, refaktor besar, atau modifikasi skema data, buat dan ajukan rencana langkah kerja terlebih dahulu sebelum menulis kode.
4. **Prinsip Kesederhanaan (KISS):** Pilih solusi yang paling sederhana, mudah dibaca, dan mudah dirawat. Hindari *over-engineering* atau abstraksi yang berlebihan.
5. **Kebijakan Dependensi (Package):** Dilarang menambahkan package/pustaka baru pada `pubspec.yaml` tanpa persetujuan eksplisit dari pengguna.

---

## 3. Standar Teknologi

- **Frontend Framework:** Flutter (versi stabil, Android target).
- **State Management:** Provider.
- **Backend & Database:** Supabase (Supabase Auth, PostgreSQL Database, GoTrue Client).

---

## 4. Keamanan & Kebijakan Data

1. **Konfigurasi Kredensial:** Konfigurasi kredensial klien (`SUPABASE_URL` dan `SUPABASE_ANON_KEY`) disuplai menggunakan `--dart-define` atau `--dart-define-from-file` (misalnya menggunakan berkas lokal `.env` yang diabaikan oleh `.gitignore`). Dilarang melakukan *hardcoding* nilai URL dan kunci pada kode sumber.
2. **Sifat Anon Key & RLS:** `SUPABASE_ANON_KEY` adalah *public client key* yang dapat diakses oleh aplikasi klien; keamanannya bukan bergantung pada kerahasiaan kunci, melainkan **wajib dilindungi oleh Supabase Row Level Security (RLS)** pada level database.
3. **Larangan Keras Service Role Key:** `service_role` key dilarang keras dimasukkan atau digunakan di sisi aplikasi klien/Flutter karena dapat melewati RLS (*bypass RLS*).
4. **Penegakan Hak Akses di Backend:** Seluruh pembatasan hak akses (CRUD) wajib ditegakkan di level database menggunakan **Supabase Row Level Security (RLS)**. Validasi di sisi frontend hanya berfungsi sebagai pembantu UX, bukan lapisan keamanan utama.

---

## 5. Standar Git & Version Control

1. **Satu Task Satu Commit:** Setiap commit mewakili penyelesaian tepat satu task.
2. **Format Pesan Commit:** Pesan commit wajib mencantumkan ID task secara konsisten.
   - Contoh format: `feat(TASK-01): inisialisasi skema tabel kos` atau `[TASK-02] Buat model data dan provider kos`.

---

## 6. Definition of Done (DoD)

Sebuah task dianggap selesai hanya jika seluruh kriteria berikut terpenuhi:
- [ ] **Analisis Kode Bersih:** Menjalankan `flutter analyze` tanpa ada *error* maupun *warning*.
- [ ] **Pengujian Unit/Widget Lulus:** Seluruh tes pada `flutter test` berhasil dieksekusi (*passed*).
- [ ] **Verifikasi Perangkat:** Aplikasi berhasil dijalankan dan diuji langsung pada perangkat/emulator target.
- [ ] **Laporan Transparan:** Menyampaikan laporan pengerjaan secara ringkas dan secara eksplisit mencantumkan hal-hal atau skenario yang belum diuji (jika ada).

---

## 7. Ketentuan Khusus Halaman About

Pada implementasi antarmuka aplikasi, halaman **About / Tentang Aplikasi** wajib menampilkan identitas pengembang berikut:
- **NIM:** `2415051015`
- **Nama:** `Gede Rio Virgiawan Saputra`
