import 'package:sqflite/sqflite.dart';

import '../models/jadwal.dart';

/// Operasi CRUD tabel `jadwal` dengan parameterized query.
class JadwalDao {
  JadwalDao(this._db);

  final DatabaseExecutor _db;

  static const String tabel = 'jadwal';

  /// Read: semua jadwal terurut hari lalu jam mulai.
  ///
  /// Jam disimpan sebagai teks "HH:mm" berdigit tetap, jadi urutan teks
  /// sama dengan urutan waktu.
  Future<List<Jadwal>> semua() async {
    final baris = await _db.query(tabel, orderBy: 'hari ASC, jam_mulai ASC');
    return baris.map(Jadwal.fromMap).toList();
  }

  /// Read: satu jadwal berdasarkan id, atau null bila tidak ada.
  Future<Jadwal?> cari(String id) async {
    final baris =
        await _db.query(tabel, where: 'id = ?', whereArgs: [id], limit: 1);
    return baris.isEmpty ? null : Jadwal.fromMap(baris.first);
  }

  /// Create: menambah jadwal baru.
  Future<void> tambah(Jadwal jadwal) async {
    await _db.insert(tabel, {...jadwal.toMap(), 'sinkron': 0});
  }

  /// Update: mengganti jadwal dengan id yang sama.
  Future<void> ubah(Jadwal jadwal) async {
    await _db.update(
      tabel,
      {...jadwal.toMap(), 'sinkron': 0},
      where: 'id = ?',
      whereArgs: [jadwal.id],
    );
  }

  /// Delete: menghapus jadwal berdasarkan id.
  Future<void> hapus(String id) async {
    await _db.delete(tabel, where: 'id = ?', whereArgs: [id]);
  }
}
