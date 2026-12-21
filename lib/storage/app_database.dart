import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/contoh_data.dart';
import 'catatan_dao.dart';
import 'jadwal_dao.dart';
import 'tugas_dao.dart';
import 'tugas_dosen_dao.dart';

/// Database SQLite lokal StudyPlanner (`study_planner.db`).
///
/// Menyimpan catatan, jadwal, dan tugas agar tetap ada setelah aplikasi
/// ditutup dan tetap tampil saat offline. Kolom `sinkron` bernilai 0 untuk
/// baris yang belum terkirim ke Firestore (dipakai pada Tahap 4).
class AppDatabase {
  AppDatabase._(this.db)
      : catatan = CatatanDao(db),
        jadwal = JadwalDao(db),
        tugas = TugasDao(db),
        tugasDosen = TugasDosenDao(db);

  final Database db;
  final CatatanDao catatan;
  final JadwalDao jadwal;
  final TugasDao tugas;
  final TugasDosenDao tugasDosen;

  static const String namaFile = 'study_planner.db';

  /// Perintah SQL untuk setiap versi skema; elemen ke-0 adalah versi 1.
  ///
  /// Untuk mengubah skema (misalnya tabel `tugas_dosen` pada Tahap 3),
  /// tambahkan elemen baru di akhir daftar. Versi database ikut naik dan
  /// perangkat yang sudah terpasang menjalankan [onUpgrade] untuk versi
  /// yang belum dimilikinya saja.
  static const List<List<String>> migrasi = [
    [
      '''
      CREATE TABLE catatan (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        isi TEXT NOT NULL DEFAULT '',
        mata_kuliah TEXT NOT NULL,
        penting INTEGER NOT NULL DEFAULT 0,
        diubah INTEGER NOT NULL,
        sinkron INTEGER NOT NULL DEFAULT 0
      )
      ''',
      '''
      CREATE TABLE jadwal (
        id TEXT PRIMARY KEY,
        mata_kuliah TEXT NOT NULL,
        hari INTEGER NOT NULL,
        jam_mulai TEXT NOT NULL,
        jam_selesai TEXT NOT NULL,
        ruang TEXT NOT NULL,
        sinkron INTEGER NOT NULL DEFAULT 0
      )
      ''',
      '''
      CREATE TABLE tugas (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        mata_kuliah TEXT NOT NULL DEFAULT '',
        tenggat INTEGER NOT NULL,
        selesai INTEGER NOT NULL DEFAULT 0,
        sinkron INTEGER NOT NULL DEFAULT 0
      )
      ''',
    ],
    // Versi 2 (Tahap 3): cache tugas dari dosen (REST API) dan drafnya.
    [
      '''
      CREATE TABLE tugas_dosen (
        kunci TEXT PRIMARY KEY,
        id_server INTEGER,
        user_id INTEGER NOT NULL,
        judul TEXT NOT NULL,
        selesai INTEGER NOT NULL DEFAULT 0,
        dibuat_lokal INTEGER NOT NULL DEFAULT 0,
        terkirim INTEGER NOT NULL DEFAULT 1
      )
      ''',
    ],
  ];

  /// Versi skema saat ini, sama dengan jumlah elemen [migrasi].
  static int get versi => migrasi.length;

  /// Membuka (atau membuat) database.
  ///
  /// [path] dapat diisi saat pengujian, misalnya [inMemoryDatabasePath].
  /// Bila [isiContoh] bernilai true, data contoh dimasukkan satu kali saat
  /// database pertama kali dibuat agar aplikasi tidak kosong saat dicoba.
  static Future<AppDatabase> buka({
    String? path,
    bool isiContoh = true,
    DateTime Function() jam = DateTime.now,
  }) async {
    final lokasi = path ?? join(await getDatabasesPath(), namaFile);
    final db = await openDatabase(
      lokasi,
      version: versi,
      onCreate: (db, versiBaru) async {
        await _jalankanMigrasi(db, 0, versiBaru);
        if (isiContoh) await _isiDataContoh(db, jam());
      },
      onUpgrade: _jalankanMigrasi,
    );
    return AppDatabase._(db);
  }

  static Future<void> _jalankanMigrasi(
      Database db, int versiLama, int versiBaru) async {
    for (var v = versiLama; v < versiBaru; v++) {
      for (final sql in migrasi[v]) {
        await db.execute(sql);
      }
    }
  }

  static Future<void> _isiDataContoh(Database db, DateTime sekarang) async {
    final batch = db.batch();
    for (final c in contohCatatan(sekarang)) {
      batch.insert(CatatanDao.tabel, c.toMap());
    }
    for (final j in contohJadwal(sekarang)) {
      batch.insert(JadwalDao.tabel, j.toMap());
    }
    for (final t in contohTugas(sekarang)) {
      batch.insert(TugasDao.tabel, t.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> tutup() => db.close();
}
