# Arsitektur Aplikasi KosFinder (Versi 1)

## 1. Pola Arsitektur Lapisan (Layered Architecture)

KosFinder menerapkan arsitektur empat lapisan:
$$\text{Screen} \longrightarrow \text{Provider} \longrightarrow \text{Repository} \longrightarrow \text{Supabase Backend}$$

```
+-------------------------------------------------------------+
| 1. SCREEN LAYER (UI Presentation)                           |
|    - Widget stateless/stateful, Form Input, Validasi UI     |
|    - Membaca state dan memicu aksi di Provider              |
+------------------------------+------------------------------+
                               v
+-------------------------------------------------------------+
| 2. PROVIDER LAYER (State Management - ChangeNotifier)        |
|    - Mengelola status UI (initial, loading, loaded, error)  |
|    - Logika bisnis filter harga & auth; memanggil Repository|
+------------------------------+------------------------------+
                               v
+-------------------------------------------------------------+
| 3. REPOSITORY LAYER (Data Abstraction)                      |
|    - KosRepository & AuthRepository                         |
|    - Transformasi respons JSON Supabase ke model data Dart  |
+------------------------------+------------------------------+
                               v
+-------------------------------------------------------------+
| 4. SUPABASE BACKEND (Auth + PostgreSQL Database + RLS)      |
|    - Layanan GoTrue Auth (JWT) & Database PostgreSQL        |
|    - Penegakan otorisasi data mutlak via Row Level Security |
+-------------------------------------------------------------+
```

---

## 2. Daftar Layar dan Alur Navigasi

```
                    +------------------------------------+
                    |            HomeScreen              |
                    | (Katalog Kos, Pencarian, Filter)   |
                    +---------+---------------+----------+
                              |               |
              (Ketuk Kos)     |               | (Ikon Tentang)
              +---------------+               +-----------------+
              v                                                 v
    +-------------------+                             +-------------------+
    |  DetailKosScreen  |                             |    AboutScreen    |
    | (Rincian Lengkap) |                             | (Identitas Dev)   |
    +-------------------+                             +-------------------+
              ^                                                 ^
              | (Ketuk Kartu Kos)                               |
              |                                                 |
    +---------+-----------------+                     +---------+---------+
    |    OwnerDashboardScreen   | <================== |    AuthScreen     |
    | (Daftar Kos Milik Akun)   |  (Login Berhasil)   | (Login/Register)  |
    +------------+--------------+                     +-------------------+
                 | (Tambah / Edit)
                 v
        +------------------+
        |  KosFormScreen   |
        | (Form Tambah/Edit|
        +------------------+
```

- **`HomeScreen`:** Halaman utama bagi Calon Penyewa (Guest). Menampilkan daftar kos publik, pencarian teks nama/lokasi, filter rentang harga sewa bulanan, kartu ringkasan dengan *placeholder* gambar, serta tombol akses ke `AuthScreen` dan `AboutScreen`.
- **`DetailKosScreen`:** Menampilkan detail lengkap kos: *placeholder* gambar, nama, tarif bulanan, alamat/lokasi teks, dan rincian fasilitas.
- **`AboutScreen`:** Menampilkan identitas pengembang:
  - **NIM:** `2415051015`
  - **Nama:** `Gede Rio Virgiawan Saputra`
- **`AuthScreen`:** Form pendaftaran dan login pemilik kos via Supabase Auth (email & password).
- **`OwnerDashboardScreen`:** Dasbor privat pemilik untuk melihat kos miliknya, tombol tambah, aksi edit & hapus (*hard delete*), dan logout.
- **`KosFormScreen`:** Form tambah dan edit data kos (nama, lokasi teks, harga numerik bulanan, dan fasilitas).

---

## 3. Rencana Basis Data & Hak Akses (Supabase)

### 3.1 Skema Tabel `public.kos`

| Kolom | Tipe Data PostgreSQL | Batasan (Constraint) | Keterangan |
|---|---|---|---|
| `id` | `UUID` | `PRIMARY KEY DEFAULT gen_random_uuid()` | Pengenal unik kos |
| `owner_id` | `UUID` | `NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE` | ID pemilik (relasi 1-to-many) |
| `name` | `TEXT` | `NOT NULL` | Nama kos |
| `description` | `TEXT` | `NULL` | Deskripsi tambahan |
| `price_per_month` | `NUMERIC(12, 2)` | `NOT NULL CHECK (price_per_month >= 0)` | Tarif sewa bulanan (numerik) |
| `location` | `TEXT` | `NOT NULL` | Alamat / keterangan lokasi teks |
| `facilities` | `TEXT` | `NOT NULL` | Daftar fasilitas |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT now()` | Waktu pembuatan data |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL DEFAULT now()` | Waktu pembaruan data |

### 3.2 Hak Akses & Matriks Row Level Security (RLS)
- **Table Grants:** `GRANT SELECT ON public.kos TO anon, authenticated;` dan `GRANT INSERT, UPDATE, DELETE ON public.kos TO authenticated;`.
- **Kebijakan RLS:**
  1. **SELECT (Publik):** `FOR SELECT TO anon, authenticated USING (true)`.
  2. **INSERT (Pemilik):** `FOR INSERT TO authenticated WITH CHECK (auth.uid() = owner_id)`.
  3. **UPDATE (Pemilik):** `FOR UPDATE TO authenticated USING (auth.uid() = owner_id) WITH CHECK (auth.uid() = owner_id)`.
  4. **DELETE (Pemilik):** `FOR DELETE TO authenticated USING (auth.uid() = owner_id)`.

---

## 4. Konfigurasi Lingkungan

1. **Injeksi Kredensial:** Variabel `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuplai saat kompilasi atau eksekusi menggunakan `--dart-define` atau `--dart-define-from-file=.env`. Dilarang melakukan *hardcode* kredensial pada kode sumber:
   ```dart
   class AppConfig {
     static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
     static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
   }
   ```
2. **Karakteristik Kunci & Keamanan:** `SUPABASE_ANON_KEY` adalah *public client key* yang dapat diakses oleh aplikasi klien (bukan rahasia yang tidak dapat diekstrak dari APK). Oleh karena itu, integritas dan isolasi data **sepenuhnya dijamin oleh penegakan Row Level Security (RLS)** di Supabase, bukan oleh kerahasiaan kunci klien.
3. **Larangan Service Role Key:** `service_role` key dilarang keras dimasukkan ke aplikasi Flutter karena memiliki hak *bypass RLS*.

---

## 5. Panduan Build APK & GitHub Release

1. **Build APK Release:**
   ```bash
   flutter build apk --release \
     --dart-define=SUPABASE_URL="https://your-project.supabase.co" \
     --dart-define=SUPABASE_ANON_KEY="your-anon-key"
   ```
   *Atau menggunakan file:* `flutter build apk --release --dart-define-from-file=.env`  
   Output: `build/app/outputs/flutter-apk/app-release.apk`.
2. **GitHub Release:**
   ```bash
   git tag -a v1.0.0 -m "Release KosFinder Versi 1.0.0"
   git push origin v1.0.0
   gh release create v1.0.0 build/app/outputs/flutter-apk/app-release.apk \
     --title "KosFinder v1.0.0" --notes "Rilis perdana aplikasi KosFinder Versi 1."
   ```

---

## 6. Daftar Package Minimal

Aplikasi hanya memerlukan **3 package minimal** tanpa dependensi berlebih:

| No | Package | Versi | Alasan Teknis | User Story |
|:---:|---|:---:|---|---|
| 1 | **`provider`** | `^6.1.2` | State management resmi sesuai `AGENTS.md`. | US01 – US08 |
| 2 | **`supabase_flutter`** | `^2.8.0` | Klien resmi Supabase (Auth & PostgreSQL RLS). | US01, US05, US06, US07, US08 |
| 3 | **`intl`** | `^0.19.0` | Format harga numerik ke mata uang Rupiah (`Rp.../bulan`). | US01, US03, US04, US06, US07 |
