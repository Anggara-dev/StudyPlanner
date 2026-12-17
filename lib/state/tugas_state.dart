import 'package:flutter/foundation.dart';

import '../models/tugas.dart';

/// Pilihan filter pada halaman Tugas.
enum FilterTugas { belum, selesai, semua }

/// State fitur Tugas: daftar tugas, status selesai, dan tenggat.
///
/// Tahap 1: data di memori. Tahap 2: dibaca/ditulis ke SQLite.
class TugasState extends ChangeNotifier {
  TugasState({List<Tugas> awal = const [], DateTime Function()? jam})
      : _items = [...awal],
        _jam = jam ?? DateTime.now;

  final List<Tugas> _items;

  /// Sumber waktu "sekarang"; dapat diganti saat pengujian.
  final DateTime Function() _jam;
  FilterTugas _filter = FilterTugas.belum;

  FilterTugas get filter => _filter;

  /// Semua tugas terurut tenggat terdekat.
  List<Tugas> get semua {
    final hasil = [..._items]..sort((a, b) => a.tenggat.compareTo(b.tenggat));
    return List.unmodifiable(hasil);
  }

  List<Tugas> get belumSelesai =>
      List.unmodifiable(semua.where((t) => !t.selesai));

  List<Tugas> get sudahSelesai =>
      List.unmodifiable(semua.where((t) => t.selesai));

  /// Tugas yang ditampilkan sesuai filter.
  List<Tugas> get tampil => switch (_filter) {
        FilterTugas.belum => belumSelesai,
        FilterTugas.selesai => sudahSelesai,
        FilterTugas.semua => semua,
      };

  /// Tugas belum selesai yang tenggatnya dalam 3 hari ke depan.
  List<Tugas> get mendekatiTenggat {
    final sekarang = _jam();
    return List.unmodifiable(
        semua.where((t) => t.mendekatiTenggat(sekarang)));
  }

  int get jumlahBelumSelesai => _items.where((t) => !t.selesai).length;
  int get jumlahTerlambat {
    final sekarang = _jam();
    return _items.where((t) => t.terlambat(sekarang)).length;
  }

  Tugas? cari(String id) {
    for (final t in _items) {
      if (t.id == id) return t;
    }
    return null;
  }

  void setFilter(FilterTugas filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void tambah(Tugas tugas) {
    _items.add(tugas);
    notifyListeners();
  }

  void ubah(Tugas tugas) {
    final i = _items.indexWhere((t) => t.id == tugas.id);
    if (i < 0) return;
    _items[i] = tugas;
    notifyListeners();
  }

  void hapus(String id) {
    _items.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void toggleSelesai(String id) {
    final t = cari(id);
    if (t == null) return;
    ubah(t.copyWith(selesai: !t.selesai));
  }
}
