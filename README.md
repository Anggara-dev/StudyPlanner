# StudyPlanner

Aplikasi Android untuk mahasiswa yang menyatukan **catatan kuliah**, **jadwal kuliah mingguan**,
dan **daftar tugas** beserta pengingat tenggat. Proyek Akhir Pemrograman Mobile – Soal A.

## Anggota Kelompok

| Nama | NIM | Pembagian tugas |
|------|-----|-----------------|
| A.Rafa Muhammad Islah | 241011016 | Tahap 1 (fondasi), Tahap 4 (Firebase) |
| Aidhil Anggara | 241011038 | Tahap 2 (SQLite dan shared_preferences) |
| Adnan Zaki  | 241011039 | Tahap 3 (REST API) |

Tahap 5 (testing dan rilis) dikerjakan bersama. Rincian ada di [docs/TAHAPAN.md](docs/TAHAPAN.md).

## Fitur

| Fitur | Status |
|-------|--------|
| Catatan: tambah, edit, hapus, tandai penting, filter per mata kuliah | ✅ Tahap 1, tersimpan di SQLite (Tahap 2) |
| Jadwal kuliah per hari, jadwal hari ini di Beranda | ✅ Tahap 1, tersimpan di SQLite (Tahap 2) |
| Tugas: tambah, edit, hapus, tandai selesai, daftar mendekati tenggat (≤ 3 hari) | ✅ Tahap 1, tersimpan di SQLite (Tahap 2) |
| Mode gelap dan filter mata kuliah terakhir | ✅ tersimpan di shared_preferences (Tahap 2) |
| Penyimpanan SQLite dan shared_preferences, data tetap ada saat offline | ✅ Tahap 2 |
| Tugas dari dosen (JSONPlaceholder `/todos`, GET dan POST), cache offline, draf dikirim ulang saat online | ✅ Tahap 3 |
| Login, sinkronisasi Firestore, Security Rules, notifikasi FCM | ⏳ Tahap 4 |
| Test lengkap, ikon, splash, signing, APK/AAB | ⏳ Tahap 5 |

## Menjalankan Aplikasi

Prasyarat: Flutter stable 3.47 atau lebih baru (Dart ≥ 3.13) dan perangkat/emulator Android.

```
flutter pub get
flutter run
```

## Menjalankan Test

```
flutter analyze
flutter test
```

## Struktur Folder

```
lib/
  main.dart          MultiProvider di atas MaterialApp
  data/              data contoh (dimasukkan sekali saat database dibuat)
  models/            Catatan, Jadwal, Tugas
  state/             ChangeNotifier: SettingsState, CatatanState, JadwalState, TugasState
  services/          ApiService dan TugasDosenRepository (Tahap 3), Firebase (Tahap 4)
  storage/           AppDatabase + DAO SQLite, PreferensiStorage (Tahap 2–3)
  pages/             halaman UI
  widgets/           widget yang dipakai ulang
  utils/             tema, format tanggal, pembuat id
test/
  helpers/           SQLite (sqflite_common_ffi), shared_preferences di memori, server API palsu
  unit/              test model, state, dan penyimpanan
  widget/            test navigasi, halaman, dan preferensi
docs/
  PROPOSAL.md        user story, wireframe, struktur data
  TAHAPAN.md         rencana 5 tahap dan alur kerja Git
```

## Endpoint API

| Metode | Endpoint |
|--------|----------|
| GET | `https://jsonplaceholder.typicode.com/todos?userId=1` |
| POST | `https://jsonplaceholder.typicode.com/todos` |

## REST API (Tahap 3)

- [lib/services/api_service.dart](lib/services/api_service.dart): `ambilTugasDosen()` (GET) dan
  `buatTugasDosen()` (POST) dengan timeout 10 detik. Kegagalan diubah menjadi `ApiException`
  berjenis `timeout`, `offline`, `server`, atau `format` dengan pesan berbahasa Indonesia.
- [lib/models/tugas_dosen.dart](lib/models/tugas_dosen.dart): `fromJson`/`toJson` untuk API dan
  `toMap`/`fromMap` untuk SQLite.
- [lib/services/tugas_dosen_repository.dart](lib/services/tugas_dosen_repository.dart) (offline-first):
  hasil GET disimpan ke tabel `tugas_dosen`; bila API gagal, cache ditampilkan dengan banner
  "Mode offline". Tugas yang dibuat saat offline disimpan sebagai draf dan dikirim ulang (POST)
  saat daftar dimuat ulang dalam keadaan online.
- [lib/pages/tugas_dosen_page.dart](lib/pages/tugas_dosen_page.dart): `FutureBuilder` dengan kondisi
  memuat, error/timeout (tombol Coba lagi), kosong, dan berisi data; tarik ke bawah untuk memuat ulang.
  Tombol "Salin ke Tugas saya" mengirim judul ke form Tugas (passing data).
- JSONPlaceholder tidak benar-benar menyimpan hasil POST (selalu membalas id 201), sehingga
  tugas buatan aplikasi disimpan di SQLite dengan kunci lokal agar tidak hilang saat data dimuat ulang.

## Penyimpanan Lokal (Tahap 2)

- **SQLite** `study_planner.db` berisi tabel `catatan`, `jadwal`, dan `tugas`
  ([lib/storage/app_database.dart](lib/storage/app_database.dart)). CRUD ada di
  `CatatanDao`, `JadwalDao`, dan `TugasDao`; semua nilai dikirim sebagai parameter
  (`where: 'id = ?'`), tidak digabung ke teks SQL.
- Kolom `sinkron` (0 = belum terkirim) disiapkan untuk sinkronisasi Firestore di Tahap 4.
- Data contoh hanya dimasukkan satu kali saat database pertama kali dibuat.
- **shared_preferences**: `mode_gelap` (bool) dan `mata_kuliah_terakhir` (String)
  ([lib/storage/preferensi_storage.dart](lib/storage/preferensi_storage.dart)).
- `main()` memuat semuanya sebelum `runApp`, sehingga data tetap tampil setelah aplikasi
  ditutup dan tanpa internet.
- Skema baru cukup ditambahkan sebagai elemen baru di daftar `AppDatabase.migrasi`; versi
  database naik otomatis. Tahap 3 menambah versi 2 (tabel `tugas_dosen`), dan perangkat yang
  sudah memasang versi 1 tetap menyimpan datanya.

## Struktur Data

Rancangan tabel SQLite, kunci shared_preferences, dan koleksi Firestore ada di
[docs/PROPOSAL.md](docs/PROPOSAL.md#6-rancangan-struktur-data).
