import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan preferensi kecil memakai shared_preferences.
///
/// Kunci mengikuti rancangan di docs/PROPOSAL.md bagian 6.3.
class PreferensiStorage {
  PreferensiStorage([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const String kunciModeGelap = 'mode_gelap';
  static const String kunciMataKuliahTerakhir = 'mata_kuliah_terakhir';

  /// Mode gelap; bawaan false (tema terang) bila belum pernah diatur.
  Future<bool> bacaModeGelap() async =>
      await _prefs.getBool(kunciModeGelap) ?? false;

  Future<void> simpanModeGelap(bool nilai) =>
      _prefs.setBool(kunciModeGelap, nilai);

  /// Filter mata kuliah terakhir di halaman Catatan; null berarti "Semua".
  Future<String?> bacaMataKuliahTerakhir() =>
      _prefs.getString(kunciMataKuliahTerakhir);

  /// Menyimpan filter terakhir; nilai null menghapus kunci (kembali ke
  /// "Semua").
  Future<void> simpanMataKuliahTerakhir(String? mataKuliah) =>
      mataKuliah == null
          ? _prefs.remove(kunciMataKuliahTerakhir)
          : _prefs.setString(kunciMataKuliahTerakhir, mataKuliah);
}
