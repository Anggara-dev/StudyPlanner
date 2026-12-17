import 'package:flutter/foundation.dart';

import '../models/catatan.dart';

/// State fitur Catatan: daftar catatan dan filter mata kuliah.
///
/// Tahap 1: data di memori. Tahap 2: dibaca/ditulis ke SQLite.
class CatatanState extends ChangeNotifier {
  CatatanState({List<Catatan> awal = const []}) : _items = [...awal];

  final List<Catatan> _items;
  String? _filter;

  /// Semua catatan: yang penting di atas, lalu yang terbaru diubah.
  List<Catatan> get semua {
    final hasil = [..._items];
    hasil.sort((a, b) {
      if (a.penting != b.penting) return a.penting ? -1 : 1;
      return b.diubah.compareTo(a.diubah);
    });
    return List.unmodifiable(hasil);
  }

  /// Mata kuliah unik yang dipakai catatan, terurut abjad.
  List<String> get daftarMataKuliah {
    final set = _items
        .map((c) => c.mataKuliah.trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return List.unmodifiable(set);
  }

  /// Mata kuliah yang sedang difilter (null = semua).
  String? get filter => _filter;

  /// Catatan yang ditampilkan sesuai filter.
  List<Catatan> get tampil {
    final f = _filter;
    if (f == null) return semua;
    return List.unmodifiable(semua.where((c) => c.mataKuliah == f));
  }

  int get jumlah => _items.length;
  int get jumlahPenting => _items.where((c) => c.penting).length;

  Catatan? cari(String id) {
    for (final c in _items) {
      if (c.id == id) return c;
    }
    return null;
  }

  void setFilter(String? mataKuliah) {
    if (_filter == mataKuliah) return;
    _filter = mataKuliah;
    notifyListeners();
  }

  void tambah(Catatan catatan) {
    _items.add(catatan);
    notifyListeners();
  }

  void ubah(Catatan catatan) {
    final i = _items.indexWhere((c) => c.id == catatan.id);
    if (i < 0) return;
    _items[i] = catatan;
    notifyListeners();
  }

  void hapus(String id) {
    _items.removeWhere((c) => c.id == id);
    if (_filter != null && !daftarMataKuliah.contains(_filter)) {
      _filter = null;
    }
    notifyListeners();
  }

  void togglePenting(String id) {
    final c = cari(id);
    if (c == null) return;
    ubah(c.copyWith(penting: !c.penting, diubah: DateTime.now()));
  }
}
