# Pencatat Kesehatan Harian — CPMK 04 (Paket 5)

- **Nama:** Bagas Setiadi
- **NIM:** H1D024075
- **Paket:** Paket 5 — Pencatat Kesehatan Harian
- **Mata Kuliah:** Pemrograman Mobile (CPMK 04)

## Deskripsi Singkat Aplikasi
Aplikasi Flutter berbasis arsitektur **MVC + GetX** yang terhubung ke backend cloud **Supabase** (PostgreSQL, Auth, dan Row Level Security). Pengguna dapat mencatat berat badan, tinggi badan, tekanan darah (sistolik/diastolik), durasi tidur, dan catatan harian secara aman di cloud, lengkap dengan perhitungan BMI otomatis, klasifikasi tekanan darah, dan grafik berat badan 30 hari terakhir.

---

## Cara Setup Supabase
1. Buat project baru di [Supabase](https://supabase.com) (paket Free).
2. Buka **SQL Editor**, salin dan jalankan isi file [`supabase/schema.sql`](supabase/schema.sql) untuk membuat tabel `public.kesehatan`, constraint validasi, generated column `bmi`, serta mengaktifkan **Row Level Security (RLS)** dengan 4 policy (`select`, `insert`, `update`, `delete`).
3. Daftarkan minimal 1 akun melalui menu Register di aplikasi (atau via Supabase Authentication), lalu jalankan [`supabase/seed.sql`](supabase/seed.sql) di SQL Editor untuk mengisi minimal 10 data contoh.
4. Salin file `.env.example` menjadi `.env`, lalu isi dengan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari **Project Settings → API** di dashboard Supabase.

---

## Cara Menjalankan Aplikasi
```bash
flutter pub get
flutter run
```
Untuk menjalankan analisis kode dan unit test:
```bash
flutter analyze
flutter test
```

---

## Status Fitur Khusus (Paket 5)
| Fitur | Deskripsi | Status |
|---|---|---|
| **F1** | Perhitungan BMI otomatis (`generated always as` di PostgreSQL + fallback getter di model) beserta kategori (**Kurus / Normal / Gemuk / Obesitas**) dengan badge warna berbeda. | ✅ Selesai |
| **F2** | Label tekanan darah (**Normal / Pra-hipertensi / Hipertensi**) dengan badge warna **hijau / oranye / merah**. | ✅ Selesai |
| **F3** | Halaman Ringkasan yang menampilkan grafik garis berat badan 30 hari terakhir menggunakan `fl_chart` beserta statistik ringkas. | ✅ Selesai |

---

## Jawaban Pertanyaan Konsep (Paket 5)

### 1. Jelaskan constraint `CHECK (diastolik < sistolik)` dan apa yang terjadi di aplikasi bila constraint ini dilanggar.
Constraint `CHECK (diastolik < sistolik)` pada tabel `public.kesehatan` adalah aturan integritas di tingkat database PostgreSQL yang menjamin nilai tekanan darah bawah (diastolik) harus selalu lebih kecil daripada tekanan darah atas (sistolik), sesuai kaidah medis.
- **Di sisi aplikasi (lapisan form):** Validator `validateDiastolik()` di `KesehatanController` memeriksa nilai input secara langsung dan menampilkan pesan error *"Diastolik harus lebih kecil dari sistolik"* sebelum data dikirim ke server.
- **Di sisi database (lapisan PostgreSQL):** Jika validasi klien dilewati (misalnya lewat request API langsung), PostgreSQL akan menolak operasi `INSERT`/`UPDATE` dan mengembalikan `PostgrestException` dengan kode **`23514`** (*check_violation*). `SupabaseErrorHelper` menangkap error tersebut dan menerjemahkannya menjadi pesan Bahasa Indonesia: *"Tekanan diastolik harus lebih kecil dari sistolik"*.

### 2. Apa kelebihan kolom terhitung (*generated column*) di database dibandingkan menghitung BMI di Dart?
1. **Single Source of Truth & Konsistensi:** Rumus BMI (`berat_kg / (tinggi_cm / 100)^2`) dihitung di satu tempat (PostgreSQL), sehingga klien lain (web, iOS, atau query SQL langsung) selalu mendapatkan nilai BMI yang persis sama tanpa risiko perbedaan pembulatan.
2. **Dapat Di-query & Di-index Langsung:** Karena menggunakan `GENERATED ALWAYS AS (...) STORED`, nilai BMI tersimpan fisik di tabel sehingga bisa langsung diurutkan (`ORDER BY bmi`), difilter (`WHERE bmi >= 25`), atau diagregasi di server tanpa harus menarik semua baris ke Dart terlebih dahulu.
3. **Aman dari Manipulasi Klien:** Nilai BMI tidak bisa diisi sembarangan oleh pengguna saat `INSERT`/`UPDATE` karena PostgreSQL menghitungnya otomatis dari `berat_kg` dan `tinggi_cm`.

### 3. Bagaimana `Obx` mengetahui kapan harus membangun ulang widget? Tunjukkan variabel `.obs` yang memicunya.
`Obx` bekerja dengan mekanisme **reactive listener** milik GetX. Ketika fungsi builder di dalam `Obx(() => ...)` dieksekusi, GetX mencatat semua variabel reaktif (`.obs`) yang properti `.value`-nya dibaca pada saat render tersebut, lalu mendaftarkan *subscription* ke masing-masing variabel. Setiap kali nilai `.obs` berubah, GetX memicu `setState` hanya pada widget `Obx` yang berlangganan variabel tersebut.

Contoh variabel `.obs` yang memicu rebuild di `KesehatanListView`:
- `controller.isLoading.value` → menampilkan/menyembunyikan `CircularProgressIndicator`.
- `controller.errorMessage.value` → menampilkan tampilan error dengan tombol **"Coba Lagi"**.
- `controller.kesehatanList` (RxList) → membangun ulang `ListView.builder` saat data ditambah, diubah, dihapus, di-refresh, atau dimuat halamannya (`loadMore`).
- `controller.isLoadingMore.value` & `controller.hasMore.value` → mengatur tombol **"Muat Lebih Banyak"** di bagian bawah daftar.
- `controller.keyword.value`, `controller.startDate.value`, dan `controller.endDate.value` → memperbarui chip filter dan memicu pencarian server.

---

## Screenshot Aplikasi & Supabase

### A. Tampilan Aplikasi (7 Screenshot)

| 1. Halaman Login | 2. Halaman Register | 3. Daftar Catatan (F1 & F2) |
| :---: | :---: | :---: |
| <img src="screenshots/01_login.jpg" width="240" alt="Halaman Login"/> | <img src="screenshots/02_register.jpg" width="240" alt="Halaman Register"/> | <img src="screenshots/03_daftar_kesehatan.jpg" width="240" alt="Daftar Catatan Kesehatan"/> |
| Autentikasi masuk menggunakan email & password via Supabase Auth. | Pendaftaran akun baru dengan validasi email, password, dan konfirmasi password. | Daftar catatan urut tanggal terbaru, pencarian server, filter tanggal, badge kategori **BMI (F1)** (*Kurus/Normal/Gemuk/Obesitas*) & **Tekanan Darah (F2)** (*Normal/Pra-hipertensi/Hipertensi*). |

| 4. Form Tambah Catatan | 5. Halaman Detail Kesehatan | 6. Dialog Konfirmasi Hapus |
| :---: | :---: | :---: |
| <img src="screenshots/04_form_tambah.jpg" width="240" alt="Form Tambah Catatan"/> | <img src="screenshots/05_detail_kesehatan.jpg" width="240" alt="Detail Kesehatan"/> | <img src="screenshots/06_dialog_hapus.jpg" width="240" alt="Dialog Konfirmasi Hapus"/> |
| Form input tanggal (DatePicker), berat, tinggi, sistolik, diastolik, jam tidur, dan catatan opsional dengan validasi sesuai constraint DB. | Menampilkan rincian lengkap catatan kesehatan beserta kartu sorotan nilai & kategori **BMI (F1)** dan **Tekanan Darah (F2)**. | Konfirmasi penghapusan data menggunakan `Get.dialog` untuk mencegah penghapusan tidak sengaja. |

#### 7. Halaman Ringkasan Grafik 30 Hari Terakhir (F3)
<p align="center">
  <img src="screenshots/07_ringkasan_grafik_30_hari.jpg" width="260" alt="Ringkasan Grafik 30 Hari"/>
</p>

> Menampilkan grafik garis tren berat badan selama 30 hari terakhir menggunakan `fl_chart`, dilengkapi kartu statistik **Rata-rata Berat**, **Rata-rata Tidur**, **Berat Terendah**, dan **Berat Tertinggi**.

---

### B. Dashboard Supabase (Policies RLS & Table Editor)

#### 8. Halaman Policies (Row Level Security)
![Supabase Policies RLS](screenshots/08_supabase_policies_rls.png)
> Menunjukkan **Row Level Security (RLS)** aktif pada tabel `public.kesehatan` dengan 4 policy lengkap (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) berbasis `auth.uid() = user_id`.

#### 9. Halaman Table Editor (`public.kesehatan`)
![Supabase Table Editor](screenshots/09_supabase_table_editor.png)
> Menunjukkan 11 baris data contoh pada tabel `public.kesehatan` di Supabase lengkap dengan kolom `user_id`, nilai `bmi` yang dihitung otomatis (*generated column*), serta indikator **4 RLS policies** aktif.

---

## Link Video Penjelasan
- **YouTube:** *(Tambahkan link video YouTube Unlisted/Public minimal 5 menit setelah direkam)*
