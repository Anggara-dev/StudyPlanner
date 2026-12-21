# Proposal Proyek Akhir – StudyPlanner

**Soal:** A – StudyPlanner (Catatan dan Jadwal Kuliah)
**Mata kuliah:** Pemrograman Mobile – Ilmu Komputer (Software Engineering), Institut Teknologi Bacharudin BJ Habibie

## 1. Latar Belakang

Mahasiswa menyimpan catatan kuliah, jadwal, dan tenggat tugas di banyak tempat: buku, galeri foto,
grup chat, dan kalender. Akibatnya catatan sulit dicari per mata kuliah, jadwal ruang sering tertukar,
dan tugas terlewat karena tenggatnya tidak terpantau. StudyPlanner menyatukan ketiganya dalam satu
aplikasi Android yang tetap bisa dipakai saat offline dan mengingatkan tugas yang mendekati tenggat.

## 2. Tujuan

1. Menyediakan tempat tunggal untuk catatan, jadwal kuliah mingguan, dan daftar tugas.
2. Memudahkan pencarian catatan dengan filter per mata kuliah dan tanda penting.
3. Mengurangi tugas terlambat melalui daftar "mendekati tenggat" dan notifikasi FCM.
4. Menjaga data tetap tersedia saat offline (SQLite) dan tersinkron ke akun pengguna (Firestore).

## 3. Ruang Lingkup

- Platform Android, Flutter stable, state management Provider.
- Data pribadi per akun (Firebase Authentication email dan kata sandi).
- Tugas dari dosen disimulasikan dengan JSONPlaceholder `/todos` (GET dan POST).
- Tidak mencakup: berbagi catatan antar pengguna, unggah berkas/gambar, dan integrasi SIAKAD.

## 4. User Story

| No | Sebagai | Saya ingin | Agar |
|----|---------|------------|------|
| US-01 | mahasiswa | menulis catatan dengan judul, isi, dan mata kuliah | materi kuliah tersimpan rapi |
| US-02 | mahasiswa | memfilter catatan per mata kuliah | cepat menemukan catatan yang dibutuhkan |
| US-03 | mahasiswa | menandai catatan sebagai penting | catatan penting selalu tampil paling atas |
| US-04 | mahasiswa | menyimpan jadwal kuliah (mata kuliah, hari, jam, ruang) | tahu kelas dan ruang berikutnya |
| US-05 | mahasiswa | melihat jadwal hari ini di Beranda | tidak perlu membuka jadwal lengkap setiap pagi |
| US-06 | mahasiswa | mencatat tugas beserta tenggatnya | semua tugas terpantau di satu tempat |
| US-07 | mahasiswa | menandai tugas sudah selesai | daftar tugas aktif tetap bersih |
| US-08 | mahasiswa | melihat tugas yang tenggatnya ≤ 3 hari | dapat memprioritaskan pekerjaan |
| US-09 | mahasiswa | menerima notifikasi pengingat tugas | tidak lupa tenggat meski aplikasi tertutup |
| US-10 | mahasiswa | melihat dan menambah tugas dari dosen | tugas dari dosen tercatat bersama tugas pribadi |
| US-11 | mahasiswa | tetap membuka jadwal dan tugas saat offline | aplikasi berguna tanpa koneksi internet |
| US-12 | mahasiswa | masuk dengan akun email | data tersimpan aman dan tersinkron antar perangkat |
| US-13 | mahasiswa | memilih tema terang atau gelap | aplikasi nyaman dipakai dan pilihan diingat |

## 5. Daftar Halaman dan Wireframe

Halaman: Login, Daftar, Beranda, Catatan, Detail Catatan, Form Catatan, Jadwal, Form Jadwal,
Tugas, Form Tugas, Tugas dari Dosen, Pengaturan (12 halaman). Navigasi utama memakai
`BottomNavigationBar` (Beranda, Catatan, Jadwal, Tugas) dan `Drawer` (Tugas dari Dosen, Pengaturan, Tentang).

```
 1. BERANDA                     2. CATATAN                     3. DETAIL CATATAN
+--------------------------+   +--------------------------+   +--------------------------+
| ≡ StudyPlanner           |   | ≡ Catatan                |   | ← Detail Catatan  ★ ✎ 🗑 |
| Kamis, 17 Des 2026       |   | [Semua][Basis Data][PM]  |   | Provider: watch vs read  |
| [3 Aktif][0 Telat][1 ★]  |   | +----------------------+ |   | (Pemrograman Mobile)     |
| Jadwal Hari Ini          |   | | Provider: watch..  ★ | |   | (17 Des 2026, 09:12)     |
| ⏰ PM Praktikum 15:30    |   | | PM · 17 Des 2026     | |   | ------------------------ |
| Mendekati Tenggat  Semua>|   | +----------------------+ |   | watch dipakai di build   |
| ⏰ Laporan P12 · Besok   |   | | Normalisasi 3NF    ☆ | |   | agar widget ikut ...     |
|                          |   | +----------------------+ |   |                          |
| [🏠][📝][📅][✔]          |   | [🏠][📝][📅][✔]     (+) |   |                          |
+--------------------------+   +--------------------------+   +--------------------------+

 4. JADWAL                      5. TUGAS                       6. FORM TUGAS
+--------------------------+   +--------------------------+   +--------------------------+
| ≡ Jadwal Kuliah          |   | ≡ Tugas                  |   | ← Tugas Baru             |
| Senin                    |   | [Belum][Selesai][Semua]  |   | [Judul tugas          ]  |
| 08:00 Pemrograman Mobile |   | ☐ Laporan Praktikum 12   |   | [Mata kuliah (opsional)] |
| 10:30 Lab Komputer 1     |   |   PM · Besok, 08:00      |   | (Basis Data)(PM)(Jarkom) |
| Kamis  (Hari ini)        |   | ☐ ERD Perpustakaan       |   | Tenggat                  |
| 15:30 PM Praktikum       |   |   BD · 2 hari lagi       |   | [📅 18 Des] [⏰ 23:59]  |
|                          |   |                          |   | [        Simpan        ] |
| [🏠][📝][📅][✔]     (+) |   | [🏠][📝][📅][✔]     (+) |   |                          |
+--------------------------+   +--------------------------+   +--------------------------+

 7. TUGAS DARI DOSEN (Tahap 3)  8. LOGIN (Tahap 4)
+--------------------------+   +--------------------------+
| ← Tugas dari Dosen    ⟳  |   |        StudyPlanner      |
| ⚠ Mode offline (cache)  |   | [Email                ]  |
| ☐ delectus aut autem     |   | [Kata sandi           ]  |
| ☑ quis ut nam facilis    |   | [         Masuk        ] |
| ...                      |   |  Belum punya akun? Daftar|
|                    (+)   |   |                          |
+--------------------------+   +--------------------------+
```

## 6. Rancangan Struktur Data

### 6.1 Model Dart

| Model | Atribut |
|-------|---------|
| `Catatan` | id, judul, isi, mataKuliah, penting, diubah |
| `Jadwal` | id, mataKuliah, hari (1 = Senin … 7 = Minggu), jamMulai, jamSelesai, ruang |
| `Tugas` | id, judul, mataKuliah, tenggat, selesai |
| `TugasDosen` (Tahap 3) | kunci, idServer, userId, judul, selesai, dibuatLokal, terkirim — dari/ke JSON `/todos` (`id`, `userId`, `title`, `completed`) |

### 6.2 SQLite (`study_planner.db`)

```sql
CREATE TABLE catatan (
  id TEXT PRIMARY KEY, judul TEXT NOT NULL, isi TEXT NOT NULL DEFAULT '',
  mata_kuliah TEXT NOT NULL, penting INTEGER NOT NULL DEFAULT 0,
  diubah INTEGER NOT NULL, sinkron INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE jadwal (
  id TEXT PRIMARY KEY, mata_kuliah TEXT NOT NULL, hari INTEGER NOT NULL,
  jam_mulai TEXT NOT NULL, jam_selesai TEXT NOT NULL, ruang TEXT NOT NULL,
  sinkron INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE tugas (
  id TEXT PRIMARY KEY, judul TEXT NOT NULL, mata_kuliah TEXT NOT NULL DEFAULT '',
  tenggat INTEGER NOT NULL, selesai INTEGER NOT NULL DEFAULT 0,
  sinkron INTEGER NOT NULL DEFAULT 0
);
-- Tahap 3 (skema versi 2): cache respons API dan draf tugas yang belum terkirim.
-- kunci = 'api-<id>' untuk data server, 'lokal-<id>' untuk tugas buatan aplikasi
-- (JSONPlaceholder selalu membalas POST dengan id 201, jadi id server tidak unik).
CREATE TABLE tugas_dosen (
  kunci TEXT PRIMARY KEY, id_server INTEGER, user_id INTEGER NOT NULL,
  judul TEXT NOT NULL, selesai INTEGER NOT NULL DEFAULT 0,
  dibuat_lokal INTEGER NOT NULL DEFAULT 0, terkirim INTEGER NOT NULL DEFAULT 1
);
```

Kolom `sinkron` menandai baris yang belum terkirim ke Firestore (pola offline-first).

### 6.3 shared_preferences

| Kunci | Tipe | Isi |
|-------|------|-----|
| `mode_gelap` | bool | Tema terang/gelap |
| `mata_kuliah_terakhir` | String | Filter catatan terakhir |
| `pengingat_aktif` (Tahap 4) | bool | Menerima notifikasi pengingat |

### 6.4 Cloud Firestore (Tahap 4)

```
users/{uid}                    nama, email, fcmToken, dibuat
users/{uid}/catatan/{id}       judul, isi, mataKuliah, penting, diubah
users/{uid}/jadwal/{id}        mataKuliah, hari, jamMulai, jamSelesai, ruang
users/{uid}/tugas/{id}         judul, mataKuliah, tenggat, selesai
```

Security Rules: dokumen hanya dapat dibaca dan ditulis bila `request.auth.uid == uid`.

## 7. Arsitektur

```
pages/ (UI)  ──context.watch/select/read──▶  state/ (ChangeNotifier)
                                                │
                                                ▼
                                   services/ (repository, API, Firebase)
                                     │                 │
                                     ▼                 ▼
                         storage/ (SQLite, prefs)   Firestore / FCM / JSONPlaceholder
```

## 8. API

| Metode | Endpoint | Keterangan |
|--------|----------|------------|
| GET | `https://jsonplaceholder.typicode.com/todos?userId=1` | Daftar tugas dari dosen |
| POST | `https://jsonplaceholder.typicode.com/todos` | Membuat tugas dosen baru (respons 201) |
