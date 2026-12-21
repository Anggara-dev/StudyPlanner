import 'package:sqflite/sqflite.dart';

import '../models/tugas_dosen.dart';

/// Cache SQLite tabel `tugas_dosen` dengan parameterized query.
///
/// Menyimpan hasil GET terakhir agar tetap tampil saat offline, serta
/// draf tugas yang dibuat di aplikasi dan belum terkirim ke server.
class TugasDosenDao {
  TugasDosenDao(this._db);

  final Database _db;

  static const String tabel = 'tugas_dosen';

  /// Read: draf/buatan aplikasi di atas, lalu data server urut id.
  Future<List<TugasDosen>> semua() async {
    final baris = await _db.query(tabel,
        orderBy: 'dibuat_lokal DESC, terkirim ASC, id_server ASC, kunci ASC');
    return baris.map(TugasDosen.fromMap).toList();
  }

  /// Read: tugas yang belum terkirim ke server.
  Future<List<TugasDosen>> belumTerkirim() async {
    final baris = await _db.query(tabel,
        where: 'terkirim = ?', whereArgs: [0], orderBy: 'kunci ASC');
    return baris.map(TugasDosen.fromMap).toList();
  }

  /// Create/Update: menyimpan satu tugas (menimpa bila kuncinya sama).
  Future<void> simpan(TugasDosen tugas) async {
    await _db.insert(tabel, tugas.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Mengganti cache data server dengan hasil GET terbaru dalam satu
  /// transaksi. Tugas buatan aplikasi tidak ikut terhapus.
  Future<void> gantiDataServer(List<TugasDosen> dariServer) async {
    await _db.transaction((txn) async {
      await txn.delete(tabel, where: 'dibuat_lokal = ?', whereArgs: [0]);
      final batch = txn.batch();
      for (final t in dariServer) {
        batch.insert(tabel, t.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  /// Delete: menghapus satu tugas berdasarkan kunci.
  Future<void> hapus(String kunci) async {
    await _db.delete(tabel, where: 'kunci = ?', whereArgs: [kunci]);
  }
}
