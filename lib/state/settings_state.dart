import 'package:flutter/material.dart';

import '../storage/preferensi_storage.dart';

/// Preferensi aplikasi: mode tema dan mata kuliah terakhir yang dipilih.
///
/// Setiap perubahan langsung ditampilkan (notifyListeners) lalu disimpan
/// ke shared_preferences melalui [PreferensiStorage]. Tanpa penyimpanan
/// (misalnya pada test), nilai hanya hidup di memori.
class SettingsState extends ChangeNotifier {
  SettingsState({
    this._modeGelap = false,
    this._mataKuliahTerakhir,
    this._penyimpanan,
  });

  bool _modeGelap;
  String? _mataKuliahTerakhir;
  final PreferensiStorage? _penyimpanan;

  /// Membuat state dengan nilai yang sudah tersimpan di perangkat.
  static Future<SettingsState> muat(PreferensiStorage penyimpanan) async {
    return SettingsState(
      modeGelap: await penyimpanan.bacaModeGelap(),
      mataKuliahTerakhir: await penyimpanan.bacaMataKuliahTerakhir(),
      penyimpanan: penyimpanan,
    );
  }

  bool get modeGelap => _modeGelap;
  ThemeMode get themeMode => _modeGelap ? ThemeMode.dark : ThemeMode.light;

  /// Filter mata kuliah terakhir pada halaman Catatan (null = semua).
  String? get mataKuliahTerakhir => _mataKuliahTerakhir;

  Future<void> setModeGelap(bool nilai) async {
    if (_modeGelap == nilai) return;
    _modeGelap = nilai;
    notifyListeners();
    await _penyimpanan?.simpanModeGelap(nilai);
  }

  Future<void> setMataKuliahTerakhir(String? mataKuliah) async {
    if (_mataKuliahTerakhir == mataKuliah) return;
    _mataKuliahTerakhir = mataKuliah;
    notifyListeners();
    await _penyimpanan?.simpanMataKuliahTerakhir(mataKuliah);
  }
}
