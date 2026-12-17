# StudyPlanner

Aplikasi Android untuk mahasiswa yang menyatukan **catatan kuliah**, **jadwal kuliah mingguan**,
dan **daftar tugas** beserta pengingat tenggat. Proyek Akhir Pemrograman Mobile – Soal A.

## Anggota Kelompok

| Nama | NIM | Pembagian tugas |
|------|-----|-----------------|
| A.Rafa Muhammad Islah | 241011016 | Tahap 1 (fondasi), Tahap 4 (Firebase) |
| Aidhil Anggara | 241011038 | Tahap 2 (SQLite dan shared_preferences) |
| Adnan Zaki  | 241011008 | Tahap 3 (REST API) |

Tahap 5 (testing dan rilis) dikerjakan bersama. Rincian ada di [docs/TAHAPAN.md](docs/TAHAPAN.md).

## Fitur

| Fitur | Status |
|-------|--------|
| Catatan: tambah, edit, hapus, tandai penting, filter per mata kuliah | ✅ Tahap 1 (data di memori) |
| Jadwal kuliah per hari, jadwal hari ini di Beranda | ✅ Tahap 1 (data di memori) |
| Tugas: tambah, edit, hapus, tandai selesai, daftar mendekati tenggat (≤ 3 hari) | ✅ Tahap 1 (data di memori) |
| Mode gelap | ✅ Tahap 1 (belum tersimpan) |
| Penyimpanan SQLite dan shared_preferences | ⏳ Tahap 2 |
| Tugas dari dosen (JSONPlaceholder `/todos`, GET dan POST) | ⏳ Tahap 3 |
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
  data/              data contoh (Tahap 1)
  models/            Catatan, Jadwal, Tugas
  state/             ChangeNotifier: SettingsState, CatatanState, JadwalState, TugasState
  services/          repository, API, Firebase (Tahap 2–4)
  storage/           shared_preferences dan SQLite (Tahap 2)
  pages/             halaman UI
  widgets/           widget yang dipakai ulang
  utils/             tema, format tanggal, pembuat id
test/
  unit/              test model dan state
  widget/            test navigasi dan halaman
docs/
  PROPOSAL.md        user story, wireframe, struktur data
  TAHAPAN.md         rencana 5 tahap dan alur kerja Git
```

## Endpoint API

| Metode | Endpoint |
|--------|----------|
| GET | `https://jsonplaceholder.typicode.com/todos?userId=1` |
| POST | `https://jsonplaceholder.typicode.com/todos` |

## Struktur Data

Rancangan tabel SQLite, kunci shared_preferences, dan koleksi Firestore ada di
[docs/PROPOSAL.md](docs/PROPOSAL.md#6-rancangan-struktur-data).
