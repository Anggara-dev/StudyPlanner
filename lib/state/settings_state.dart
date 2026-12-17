import 'package:flutter/material.dart';

/// Preferensi aplikasi: mode tema dan mata kuliah terakhir yang dipilih.
///
/// Tahap 1: disimpan di memori. Tahap 2: dipersist ke shared_preferences.
class SettingsState extends ChangeNotifier {
  SettingsState({this._modeGelap = false, this._mataKuliahTerakhir});

  bool _modeGelap;
  String? _mataKuliahTerakhir;

  bool get modeGelap => _modeGelap;
  ThemeMode get themeMode => _modeGelap ? ThemeMode.dark : ThemeMode.light;

  /// Filter mata kuliah terakhir pada halaman Catatan (null = semua).
  String? get mataKuliahTerakhir => _mataKuliahTerakhir;

  void setModeGelap(bool nilai) {
    if (_modeGelap == nilai) return;
    _modeGelap = nilai;
    notifyListeners();
  }

  void setMataKuliahTerakhir(String? mataKuliah) {
    if (_mataKuliahTerakhir == mataKuliah) return;
    _mataKuliahTerakhir = mataKuliah;
    notifyListeners();
  }
}
