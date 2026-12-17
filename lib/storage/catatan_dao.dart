import 'package:sqflite/sqflite.dart';

import '../models/catatan.dart';

/// Operasi CRUD tabel `catatan`.
///
/// Nilai dari pengguna selalu dikirim sebagai parameter (`?` dengan
/// `whereArgs` atau map `values`), tidak pernah digabung ke teks SQL,
/// sehingga aman dari SQL injection.
class CatatanDao {
  CatatanDao(this._db);

  final DatabaseExecutor _db;

  static const String tabel = 'catatan';

  /// Read: semua catatan, yang penting di atas lalu yang terbaru diubah.
  Future<List<Catatan>> semua() async {
    final baris = await _db.query(tabel, orderBy: 'penting DESC, diubah DESC');
    return baris.map(Catatan.fromMap).toList();
  }

  /// Read: satu catatan berdasarkan id, atau null bila tidak ada.
  Future<Catatan?> cari(String id) async {
    final baris =
        await _db.query(tabel, where: 'id = ?', whereArgs: [id], limit: 1);
    return baris.isEmpty ? null : Catatan.fromMap(baris.first);
  }

  /// Create: menambah catatan baru dan menandainya belum tersinkron.
  Future<void> tambah(Catatan catatan) async {
    await _db.insert(tabel, {...catatan.toMap(), 'sinkron': 0});
  }

  /// Update: mengganti isi catatan dengan id yang sama.
  Future<void> ubah(Catatan catatan) async {
    await _db.update(
      tabel,
      {...catatan.toMap(), 'sinkron': 0},
      where: 'id = ?',
      whereArgs: [catatan.id],
    );
  }

  /// Delete: menghapus catatan berdasarkan id.
  Future<void> hapus(String id) async {
    await _db.delete(tabel, where: 'id = ?', whereArgs: [id]);
  }
}
