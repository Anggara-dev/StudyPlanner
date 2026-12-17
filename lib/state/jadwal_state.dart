import 'package:flutter/foundation.dart';

import '../models/jadwal.dart';

/// State fitur Jadwal kuliah mingguan.
///
/// Tahap 1: data di memori. Tahap 2: dibaca/ditulis ke SQLite.
class JadwalState extends ChangeNotifier {
  JadwalState({List<Jadwal> awal = const []}) : _items = [...awal];

  final List<Jadwal> _items;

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

  void tambah(Jadwal jadwal) {
    _items.add(jadwal);
    notifyListeners();
  }

  void ubah(Jadwal jadwal) {
    final i = _items.indexWhere((j) => j.id == jadwal.id);
    if (i < 0) return;
    _items[i] = jadwal;
    notifyListeners();
  }

  void hapus(String id) {
    _items.removeWhere((j) => j.id == id);
    notifyListeners();
  }
}
