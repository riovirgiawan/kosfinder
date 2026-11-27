# Product Requirements Document (PRD) - KosFinder (Versi 1)

## 1. Masalah dan Tujuan yang Dapat Diukur

### 1.1 Masalah
1. Calon penyewa kos (mahasiswa/pekerja) kesulitan mencari dan membandingkan tempat kos karena informasi harga, lokasi, dan fasilitas tersebar secara tidak terstruktur.
2. Pemilik kos membutuhkan media digital terpusat yang sederhana untuk mempromosikan dan mengelola informasi kos mereka secara mandiri.

### 1.2 Tujuan yang Dapat Diukur (Measurable Goals)
1. **Aksesibilitas Cepat:** Calon penyewa dapat menelusuri daftar kos dan membuka detail kos dalam waktu $\le 3$ detik sejak aplikasi dibuka.
2. **Efisiensi Pencarian:** Pengguna dapat menemukan kos berdasarkan kata kunci nama/lokasi atau rentang harga bulanan dengan hasil ditampilkan dalam waktu $\le 500$ ms setelah kriteria dimasukkan.
3. **Keamanan Data Mutlak:** Tingkat keberhasilan pencegahan manipulasi data antar-pemilik mencapai $100\%$, divalidasi dengan penolakan operasi CRUD kos milik pemilik lain melalui aturan backend *Row Level Security* (RLS).
4. **Tingkat Keberhasilan Pengelolaan:** Pemilik kos terdaftar dapat menambahkan atau memperbarui data kos miliknya dalam waktu $\le 1$ menit dengan tingkat keberhasilan simpan data $100\%$ pada kondisi jaringan normal.

---

## 2. Pengguna (User Personas)

1. **Calon Penyewa (Guest):**
   - Mahasiswa, pekerja, atau masyarakat umum yang mencari tempat tinggal sementara.
   - Karakteristik: Mengakses aplikasi tanpa registrasi/login (*guest mode*).
   - Kebutuhan: Melihat daftar kos, mencari berdasarkan nama/lokasi, memfilter rentang harga bulanan, dan melihat informasi detail kos.
2. **Pemilik Kos (Authenticated User):**
   - Individu penyedia kamar kos.
   - Karakteristik: Memiliki akun terdaftar dan terautentikasi melalui Supabase Auth.
   - Kebutuhan: Mengelola data kos miliknya (tambah baru, ubah rincian, dan hapus data secara permanen). Satu pemilik dapat memiliki banyak data kos (*1-to-many*).

---

## 3. Cakupan Versi 1 (Scope)

### 3.1 Fitur yang Masuk (In-Scope)
- Penjelajahan katalog kos bagi Guest tanpa kewajiban login.
- Pencarian kos berdasarkan teks (nama kos atau keterangan lokasi).
- Penyaringan (*filter*) kos berdasarkan rentang harga sewa bulanan.
- Halaman detail kos (nama, deskripsi, harga bulanan, alamat/lokasi teks, fasilitas, dan *placeholder* gambar).
- Autentikasi Pemilik Kos (Registrasi akun baru, Login, dan Logout via Supabase Auth).
- Manajemen data kos oleh pemilik akun (Create, Read, Update, Hard Delete).
- Penegakan otorisasi di level basis data menggunakan Supabase *Row Level Security* (RLS).
- Komponen *placeholder* visual seragam untuk representasi foto kos.

### 3.2 Fitur yang Tidak Masuk (Out-of-Scope)
- Unggah foto kos dari kamera, galeri lokal, atau penyimpanan Supabase Storage.
- Sistem percakapan langsung (*in-app chat*), tombol pintas WhatsApp, atau panggilan telepon langsung.
- Sistem pembayaran sewa *online* atau gerbang pembayaran (*payment gateway*).
- Integrasi peta interaktif, titik koordinat GPS, dan rute navigasi.
- Sistem ulasan, rating, dan testimoni penyewa.
- Pengelolaan status ketersediaan atau jumlah sisa kamar.
- Filter klasifikasi gender kos (putra/putri/campur) dan periode sewa selain bulanan.

---

## 4. Non-Functional Requirements (NFR)

Setiap kebutuhan non-fungsional harus dapat diuji (*testable*):

1. **Keamanan (Security):**
   - *Kriteria:* Hak akses operasi tulis (*insert, update, delete*) wajib divalidasi langsung oleh Supabase RLS. Hanya pengguna yang terautentikasi dengan `owner_id = auth.uid()` yang diizinkan memperbarui atau menghapus data.
   - *Metode Pengujian:* Eksekusi perintah `UPDATE`/`DELETE` via REST API Supabase menggunakan token pengguna B terhadap baris kos milik pengguna A; sistem harus mengembalikan kode respons `403 Forbidden` atau `200 OK` dengan 0 baris terdampak (data tidak berubah).
2. **Keandalan (Reliability):**
   - *Kriteria:* Aplikasi harus mampu menangani kegagalan jaringan internet tanpa *crash* (*graceful error handling*) dan menyediakan opsi coba lagi (*retry*).
   - *Metode Pengujian:* Jalankan aplikasi pada kondisi *Airplane Mode* / tanpa koneksi; antarmuka wajib menampilkan komponen pesan kegagalan jaringan beserta tombol *Muat Ulang*, tanpa memicu *unhandled exception*.
3. **Kemudahan Penggunaan (Usability):**
   - *Kriteria:* Antarmuka dirancang menggunakan pedoman Material Design 3 yang intuitif, di mana alur penelusuran dari beranda ke detail kos dapat diselesaikan dalam $\le 2$ ketukan (*taps*).
   - *Metode Pengujian:* Pengujian pengguna (*task completion*); 5 responden baru dapat menemukan dan membuka detail kos target dalam waktu $\le 10$ detik tanpa instruksi panduan.
4. **Performa (Performance):**
   - *Kriteria:* Waktu rendering daftar kos awal tidak boleh melebihi 2 detik pada koneksi internet $\ge 10$ Mbps, dan pemfilteran harga lokal merespons dalam waktu $\le 500$ ms.
   - *Metode Pengujian:* Pengukuran latensi menggunakan Flutter DevTools Timeline & Network Profiler pada emulator Pixel 5.
5. **Privasi (Privacy):**
   - *Kriteria:* Tidak ada data pribadi calon penyewa yang disimpan atau dilacak (tanpa *tracker*). Data kredensial pemilik (kata sandi) tidak boleh disimpan dalam teks polos dan tidak boleh diekspos melalui endpoint publik.
   - *Metode Pengujian:* Inspeksi skema tabel publik dan *payload* respons jaringan; pastikan kolom `password_hash` atau data akun privat tidak dapat diakses oleh peran `anon`.

---

## 5. User Stories & Acceptance Criteria

### US01: Melihat Daftar Kos
Sebagai **Calon Penyewa (Guest)**, saya ingin melihat daftar seluruh kos yang tersedia tanpa login, sehingga saya dapat mengetahui pilihan tempat kos yang ada.

- **US01-AC1 (Tampilan Awal Berhasil):**
  - *Given* pengguna berada di beranda aplikasi dan perangkat terhubung ke internet.
  - *When* aplikasi memuat data katalog.
  - *Then* daftar kartu kos ditampilkan lengkap dengan nama, lokasi teks, harga per bulan, fasilitas, dan *placeholder* gambar.
- **US01-AC2 (Penanganan Gagal Koneksi Internet):**
  - *Given* perangkat pengguna tidak memiliki koneksi internet.
  - *When* pengguna membuka aplikasi atau menyegarkan halaman daftar kos.
  - *Then* sistem tidak mengalami *crash*, menampilkan pesan kesalahan *"Koneksi internet bermasalah"*, dan menyediakan tombol *"Coba Lagi"*.

---

### US02: Mencari Kos Berdasarkan Nama atau Lokasi
Sebagai **Calon Penyewa (Guest)**, saya ingin mencari kos berdasarkan kata kunci teks nama atau lokasi, sehingga saya dapat menemukan kos di tempat yang spesifik dengan cepat.

- **US02-AC1 (Pencarian Ditemukan):**
  - *Given* pengguna berada pada halaman pencarian.
  - *When* pengguna memasukkan kata kunci teks (contoh: *"Sukabirus"*) pada bilah pencarian.
  - *Then* sistem menampilkan daftar kos yang nama atau keterangan lokasinya memuat kata kunci tersebut (pencocokan tidak peka huruf besar-kecil).
- **US02-AC2 (Penanganan Hasil Pencarian Kosong):**
  - *Given* pengguna memasukkan kata kunci yang tidak cocok dengan data kos mana pun (contoh: *"ZzzXy123"*).
  - *When* sistem menyelesaikan pencarian.
  - *Then* sistem menampilkan status kosong dengan ilustrasi/pesan *"Tidak ada kos yang cocok dengan pencarian Anda"*.

---

### US03: Menyaring Kos Berdasarkan Rentang Harga
Sebagai **Calon Penyewa (Guest)**, saya ingin menyaring kos berdasarkan rentang harga bulanan, sehingga saya hanya melihat kos yang sesuai dengan anggaran saya.

- **US03-AC1 (Penyaringan Berhasil):**
  - *Given* pengguna membuka panel penyaring harga.
  - *When* pengguna menetapkan batas harga minimum dan maksimum (contoh: Rp500.000 - Rp1.500.000 per bulan) lalu menerapkan filter.
  - *Then* daftar kos yang tampil hanya yang memiliki harga bulanan di dalam rentang tersebut.
- **US03-AC2 (Rentang Harga Tanpa Hasil):**
  - *Given* pengguna menetapkan rentang harga yang tidak mencakup harga kos mana pun yang terdaftar.
  - *When* tombol terapkan filter ditekan.
  - *Then* sistem menampilkan pesan *"Tidak ada kos pada rentang harga yang dipilih"* beserta opsi untuk mengatur ulang (*reset*) filter.

---

### US04: Melihat Detail Informasi Kos
Sebagai **Calon Penyewa (Guest)**, saya ingin membuka rincian sebuah tempat kos, sehingga saya dapat mempelajari fasilitas dan alamat lengkapnya secara saksama.

- **US04-AC1 (Navigasi ke Halaman Detail):**
  - *Given* pengguna melihat salah satu kartu kos pada daftar.
  - *When* kartu kos tersebut diketuk.
  - *Then* aplikasi membuka halaman detail yang menampilkan *placeholder* gambar, nama kos, harga per bulan, keterangan lokasi teks lengkap, dan rincian fasilitas.
- **US04-AC2 (Navigasi Kembali):**
  - *Given* pengguna berada di halaman detail kos.
  - *When* tombol kembali (*back*) diketuk.
  - *Then* aplikasi kembali ke posisi daftar kos sebelumnya tanpa kehilangan konteks pencarian/filter.

---

### US05: Autentikasi Pemilik Kos
Sebagai **Pemilik Kos**, saya ingin mendaftar dan masuk ke akun saya, sehingga saya dapat mengelola properti kos yang saya miliki.

- **US05-AC1 (Registrasi dan Login Berhasil):**
  - *Given* pengguna berada pada form autentikasi pemilik.
  - *When* pengguna memasukkan email dan kata sandi valid lalu menekan tombol masuk/daftar.
  - *Then* Supabase Auth memvalidasi sesi dan mengarahkan pengguna ke dasbor kelola kos milik saya.
- **US05-AC2 (Validasi Kredensial Salah):**
  - *Given* pengguna memasukkan kombinasi email/kata sandi yang keliru.
  - *When* pengguna menekan tombol masuk.
  - *Then* sistem menolak autentikasi dan menampilkan notifikasi kesalahan *"Email atau kata sandi tidak valid"*.

---

### US06: Menambahkan Data Kos Baru
Sebagai **Pemilik Kos yang telah login**, saya ingin menambahkan data kos baru, sehingga kos saya dapat dipromosikan dan dilihat oleh calon penyewa.

- **US06-AC1 (Penyimpanan Kos Baru Sukses):**
  - *Given* pemilik kos telah berhasil login dan membuka form tambah kos.
  - *When* pemilik mengisi nama kos, lokasi teks, harga sewa per bulan (angka valid), fasilitas, lalu menekan tombol simpan.
  - *Then* data tersimpan di Supabase dengan kolom `owner_id` terisi ID pemilik aktif, dan kos tersebut langsung muncul pada daftar kelola pemilik maupun katalog publik.
- **US06-AC2 (Validasi Form Tidak Lengkap):**
  - *Given* pemilik mengosongkan kolom wajib (nama kos atau harga sewa).
  - *When* tombol simpan ditekan.
  - *Then* sistem mencegah pengiriman data ke server dan menandai kolom input dengan peringatan *"Kolom ini wajib diisi"*.

---

### US07: Mengubah Data Kos Milik Sendiri
Sebagai **Pemilik Kos yang telah login**, saya ingin memperbarui informasi kos milik saya sendiri, sehingga informasi yang ditampilkan kepada calon penyewa tetap akurat.

- **US07-AC1 (Pembaruan Data Berhasil):**
  - *Given* pemilik membuka formulir edit untuk kos yang ia miliki (`owner_id == auth.uid()`).
  - *When* pemilik mengubah informasi harga atau fasilitas lalu menekan tombol perbarui.
  - *Then* data kos di database Supabase terbarui dan halaman detail menampilkan informasi terbaru.
- **US07-AC2 (Penolakan Manipulasi Data Pemilik Lain via Supabase RLS):**
  - *Given* seorang pengguna/pemilik mencoba mengirimkan permintaan pembaruan data untuk ID kos yang terdaftar atas nama pemilik lain.
  - *When* permintaan update dieksekusi ke backend Supabase.
  - *Then* Supabase RLS memblokir aksi tersebut, data tidak berubah di database, dan antarmuka menampilkan pesan *"Anda tidak memiliki hak untuk mengubah data ini"*.

---

### US08: Menghapus Data Kos Milik Sendiri
Sebagai **Pemilik Kos yang telah login**, saya ingin menghapus data kos milik saya sendiri secara permanen, sehingga kos yang sudah tidak beroperasi tidak lagi muncul di aplikasi.

- **US08-AC1 (Hard Delete Kos Milik Sendiri):**
  - *Given* pemilik berada di daftar kelola kos dan memilih salah satu kos miliknya untuk dihapus.
  - *When* pemilik mengonfirmasi dialog penghapusan.
  - *Then* baris data kos tersebut dihapus secara permanen (*hard delete*) dari tabel Supabase dan hilang dari katalog publik.
- **US08-AC2 (Penolakan Penghapusan Kos Pemilik Lain via Supabase RLS):**
  - *Given* seorang pengguna/pemilik mencoba mengirimkan instruksi hapus terhadap ID kos milik pemilik lain.
  - *When* permintaan hapus dikirimkan ke backend Supabase.
  - *Then* Supabase RLS menolak permintaan tersebut, data tetap utuh di database, dan sistem memunculkan galat otorisasi.

---

## 6. Daftar Pertanyaan Klarifikasi Lanjutan (Hal yang Masih Ambigu)

Meskipun batas cakupan Versi 1 telah didefinisikan secara tegas, beberapa detail teknis minor berikut perlu dipastikan pada tahap perancangan teknis/skema basis data berikutnya:

1. **Struktur Data Fasilitas Kos:** Apakah fasilitas disimpan sebagai deretan teks bebas (contoh: *"WiFi, Kamar Mandi Dalam, Kasur"*) atau berupa *array of strings* di kolom PostgreSQL Supabase?
2. **Format Validasi Nomor Kontak Pemilik:** Jika di masa mendatang nomor telepon pemilik ditambahkan pada profil pemilik, apakah pada Versi 1 tabel profil pemilik sudah perlu menyiapkan kolom nomor telepon (meskipun belum ditampilkan di UI detail kos)?
3. **Mekanisme Logout & Pergantian Peran:** Apakah aplikasi menyediakan tombol kembali ke *Mode Tamu/Penyewa* secara eksplisit di antarmuka saat pemilik kos melakukan *Logout*?
4. **Batas Maksimal Entri Kos per Akun:** Apakah ada pembatasan jumlah maksimal data kos yang dapat dibuat oleh satu akun pemilik pada rilis Versi 1?
