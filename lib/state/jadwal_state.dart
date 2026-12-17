import 'package:flutter/foundation.dart';

import '../models/jadwal.dart';
import '../storage/jadwal_dao.dart';

/// State fitur Jadwal kuliah mingguan.
///
/// Data di memori untuk tampilan; setiap perubahan ditulis ke SQLite
/// melalui [JadwalDao] bila penyimpanan diberikan.
class JadwalState extends ChangeNotifier {
  JadwalState({List<Jadwal> awal = const [], this._penyimpanan})
      : _items = [...awal];

  /// Membuat state berisi jadwal yang tersimpan di SQLite.
  static Future<JadwalState> muat(JadwalDao penyimpanan) async =>
      JadwalState(awal: await penyimpanan.semua(), penyimpanan: penyimpanan);

  final List<Jadwal> _items;
  final JadwalDao? _penyimpanan;

  /// Semua jadwal terurut hari lalu jam mulai.
  List<Jadwal> get semua {
    final hasil = [..._items]..sort((a, b) {
        if (a.hari != b.hari) return a.hari.compareTo(b.hari);
        return a.menitMulai.compareTo(b.menitMulai);
      });
    return List.unmodifiable(hasil);
  }

  int get jumlah => _items.length;

  /// Jadwal pada [hari] (1 = Senin ... 7 = Minggu), terurut jam mulai.
  List<Jadwal> jadwalHari(int hari) =>
      List.unmodifiable(semua.where((j) => j.hari == hari));

  /// Hari-hari yang memiliki jadwal, terurut.
  List<int> get hariTerisi {
    final hari = _items.map((j) => j.hari).toSet().toList()..sort();
    return List.unmodifiable(hari);
  }

  List<String> get daftarMataKuliah {
    final set = _items.map((j) => j.mataKuliah).toSet().toList()..sort();
    return List.unmodifiable(set);
  }

  Future<void> tambah(Jadwal jadwal) async {
    _items.add(jadwal);
    notifyListeners();
    await _penyimpanan?.tambah(jadwal);
  }

  Future<void> ubah(Jadwal jadwal) async {
    final i = _items.indexWhere((j) => j.id == jadwal.id);
    if (i < 0) return;
    _items[i] = jadwal;
    notifyListeners();
    await _penyimpanan?.ubah(jadwal);
  }

  Future<void> hapus(String id) async {
    _items.removeWhere((j) => j.id == id);
    notifyListeners();
    await _penyimpanan?.hapus(id);
  }
}
