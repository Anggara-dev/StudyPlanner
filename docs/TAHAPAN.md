# Rencana Pengerjaan 5 Tahap

Setiap tahap diakhiri dengan `flutter analyze` bersih dan `flutter test` lulus, lalu di-commit
dan di-push oleh anggota penanggung jawab (PJ) tahap tersebut dari akun GitHub-nya sendiri.
Isi kolom PJ setelah pembagian tugas kelompok disepakati.

| Tahap | Isi | Materi | Minggu | PJ | Status |
|-------|-----|--------|--------|----|--------|
| 1 | Fondasi: struktur folder, model, 4 ChangeNotifier, navigasi (BottomNavigationBar + Drawer), 10 halaman kerangka, proposal | P6, P7 | 1 | A.Rafa Muhammad Islah | ✅ |
| 2 | Data lokal: SQLite 3 tabel + CRUD parameterized, shared_preferences (tema, mata kuliah terakhir), data tetap ada setelah aplikasi ditutup | P9 | 1 | Aidhil Anggara | ✅ |
| 3 | REST API: `TugasDosen` + `ApiService` (GET dan POST `/todos`), FutureBuilder dengan loading/error/kosong/timeout, cache SQLite untuk offline | P8, P9 | 1 | Adnan Zaki | ✅ |
| 4 | Firebase: Auth + AuthGate, Firestore per pengguna (StreamBuilder), sinkronisasi offline-first, Security Rules, FCM pengingat | P10 | 2 | A.Rafa Muhammad Islah | ⏳ |
| 5 | Kualitas dan rilis: ≥ 8 unit test, ≥ 4 widget test, 1 integration test, DevTools, ikon, splash, versi, signing, APK/AAB, README final, tag `v1.0.0` | P11, P12 | 2 | Semua anggota | ⏳ |

Feature freeze setelah Tahap 4; Tahap 5 hanya perbaikan bug, pengujian, dan rilis.

## Pesan commit yang disarankan

| Tahap | Pesan commit |
|-------|--------------|
| 1 | `feat: fondasi StudyPlanner (model, Provider, navigasi, halaman kerangka)` |
| 2 | `feat: penyimpanan lokal SQLite dan shared_preferences` |
| 3 | `feat: tugas dari dosen via REST API dengan cache offline` |
| 4 | `feat: integrasi Firebase Auth, Firestore, Security Rules, dan FCM` |
| 5 | `test: unit, widget, dan integration test` lalu `build: ikon, splash, signing, dan rilis v1.0.0` |

Satu tahap boleh dipecah menjadi beberapa commit kecil yang bermakna.

## Alur kerja Git kelompok

1. Ketua membuat repository di GitHub lalu menambahkan anggota sebagai *collaborator*
   (Settings → Collaborators).
2. Setiap anggota meng-clone repository sekali:
   `git clone https://github.com/<akun>/<repo>.git`
3. Sebelum mulai bekerja selalu ambil perubahan terbaru: `git pull`
4. Setelah tahapnya selesai dan quality gate lulus:
   ```
   flutter analyze
   flutter test
   git add .
   git commit -m "<pesan commit>"
   git push
   ```
5. Anggota lain menjalankan `git pull` sebelum melanjutkan tahap berikutnya.

Pastikan `git config user.name` dan `git config user.email` di laptop masing-masing sesuai akun
GitHub sendiri agar kontribusi tercatat atas nama yang benar.

Kredensial (`android/key.properties`, `*.jks`) tidak boleh di-commit; keduanya sudah ada di `.gitignore`.
