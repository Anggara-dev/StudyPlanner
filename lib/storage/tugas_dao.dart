import 'package:sqflite/sqflite.dart';

import '../models/tugas.dart';

/// Operasi CRUD tabel `tugas` dengan parameterized query.
class TugasDao {
  TugasDao(this._db);

  final DatabaseExecutor _db;

  static const String tabel = 'tugas';

  /// Read: semua tugas terurut tenggat terdekat.
  Future<List<Tugas>> semua() async {
    final baris = await _db.query(tabel, orderBy: 'tenggat ASC');
    return baris.map(Tugas.fromMap).toList();
  }

  /// Read: satu tugas berdasarkan id, atau null bila tidak ada.
  Future<Tugas?> cari(String id) async {
    final baris =
        await _db.query(tabel, where: 'id = ?', whereArgs: [id], limit: 1);
    return baris.isEmpty ? null : Tugas.fromMap(baris.first);
  }

  /// Create: menambah tugas baru.
  Future<void> tambah(Tugas tugas) async {
    await _db.insert(tabel, {...tugas.toMap(), 'sinkron': 0});
  }

  /// Update: mengganti tugas dengan id yang sama, termasuk status selesai.
  Future<void> ubah(Tugas tugas) async {
    await _db.update(
      tabel,
      {...tugas.toMap(), 'sinkron': 0},
      where: 'id = ?',
      whereArgs: [tugas.id],
    );
  }

  /// Delete: menghapus tugas berdasarkan id.
  Future<void> hapus(String id) async {
    await _db.delete(tabel, where: 'id = ?', whereArgs: [id]);
  }
}
