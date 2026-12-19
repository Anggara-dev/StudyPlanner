import 'package:flutter/foundation.dart';

import '../models/catatan.dart';
import '../storage/catatan_dao.dart';

/// State fitur Catatan: daftar catatan dan filter mata kuliah.
///
/// Daftar disimpan di memori agar getter tetap sinkron dan cepat. Setiap
/// perubahan langsung ditampilkan lalu ditulis ke SQLite melalui
/// [CatatanDao]. Tanpa penyimpanan (misalnya pada test) state hanya
/// bekerja di memori.
class CatatanState extends ChangeNotifier {
  CatatanState({
    List<Catatan> awal = const [],
    this._penyimpanan,
    String? filterAwal,
  }) : _items = [...awal] {
    // Filter terakhir hanya dipulihkan bila mata kuliahnya masih ada.
    if (filterAwal != null && daftarMataKuliah.contains(filterAwal)) {
      _filter = filterAwal;
    }
  }

  /// Membuat state berisi catatan yang tersimpan di SQLite.
  static Future<CatatanState> muat(CatatanDao penyimpanan,
          {String? filterAwal}) async =>
      CatatanState(
        awal: await penyimpanan.semua(),
        penyimpanan: penyimpanan,
        filterAwal: filterAwal,
      );

  final List<Catatan> _items;
  final CatatanDao? _penyimpanan;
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

  Future<void> tambah(Catatan catatan) async {
    _items.add(catatan);
    notifyListeners();
    await _penyimpanan?.tambah(catatan);
  }

  Future<void> ubah(Catatan catatan) async {
    final i = _items.indexWhere((c) => c.id == catatan.id);
    if (i < 0) return;
    _items[i] = catatan;
    _resetFilterBilaKosong();
    notifyListeners();
    await _penyimpanan?.ubah(catatan);
  }

  Future<void> hapus(String id) async {
    _items.removeWhere((c) => c.id == id);
    _resetFilterBilaKosong();
    notifyListeners();
    await _penyimpanan?.hapus(id);
  }

  /// Kembali ke "Semua" bila mata kuliah yang difilter tidak lagi dipakai
  /// catatan mana pun, agar daftar tidak kosong tanpa chip terpilih.
  void _resetFilterBilaKosong() {
    if (_filter != null && !daftarMataKuliah.contains(_filter)) {
      _filter = null;
    }
  }

  Future<void> togglePenting(String id) async {
    final c = cari(id);
    if (c == null) return;
    await ubah(c.copyWith(penting: !c.penting, diubah: DateTime.now()));
  }
}
