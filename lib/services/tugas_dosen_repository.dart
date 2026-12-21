import '../models/tugas_dosen.dart';
import '../storage/tugas_dosen_dao.dart';
import '../utils/id_generator.dart';
import 'api_service.dart';

/// Hasil memuat tugas dari dosen.
class HasilTugasDosen {
  const HasilTugasDosen({
    required this.daftar,
    this.dariCache = false,
    this.galat,
  });

  final List<TugasDosen> daftar;

  /// True bila data diambil dari SQLite karena API gagal (mode offline).
  final bool dariCache;

  /// Penyebab API gagal, bila [dariCache] true.
  final ApiException? galat;

  int get jumlahBelumTerkirim => daftar.where((t) => !t.terkirim).length;
}

/// Hasil membuat tugas baru: terkirim ke server atau tersimpan sebagai draf.
class HasilBuatTugas {
  const HasilBuatTugas(this.tugas, {this.galat});

  final TugasDosen tugas;
  final ApiException? galat;

  bool get terkirim => tugas.terkirim;
}

/// Menggabungkan REST API dan cache SQLite dengan pola offline-first.
///
/// - [muat]: GET dari API lalu simpan ke cache; bila gagal, tampilkan
///   cache. Draf yang belum terkirim ikut dikirim ulang saat online.
/// - [buat]: simpan draf ke SQLite dulu, lalu POST; bila gagal, draf
///   tetap tersimpan dan dikirim ulang pada [muat] berikutnya.
class TugasDosenRepository {
  TugasDosenRepository({required this._api, required this._dao});

  final ApiService _api;
  final TugasDosenDao _dao;

  Future<HasilTugasDosen> muat() async {
    try {
      final dariServer = await _api.ambilTugasDosen();
      await _dao.gantiDataServer(dariServer);
      await kirimUlangDraf();
      return HasilTugasDosen(daftar: await _dao.semua());
    } on ApiException catch (e) {
      final cache = await _dao.semua();
      // Belum pernah berhasil mengambil data: tampilkan sebagai error.
      if (cache.isEmpty) rethrow;
      return HasilTugasDosen(daftar: cache, dariCache: true, galat: e);
    }
  }

  /// Membaca cache saja tanpa memanggil API.
  Future<HasilTugasDosen> bacaCache({bool dariCache = false}) async =>
      HasilTugasDosen(daftar: await _dao.semua(), dariCache: dariCache);

  Future<HasilBuatTugas> buat(String judul) async {
    final draf = TugasDosen.draf(kunci: 'lokal-${buatId()}', judul: judul);
    await _dao.simpan(draf);
    try {
      final balasan = await _api.buatTugasDosen(draf);
      final terkirim = draf.sudahTerkirim(balasan.idServer ?? 0);
      await _dao.simpan(terkirim);
      return HasilBuatTugas(terkirim);
    } on ApiException catch (e) {
      return HasilBuatTugas(draf, galat: e);
    }
  }

  /// Mengirim ulang draf yang belum terkirim. Berhenti pada kegagalan
  /// pertama (biasanya karena masih offline). Mengembalikan jumlah draf
  /// yang berhasil dikirim.
  Future<int> kirimUlangDraf() async {
    var berhasil = 0;
    for (final draf in await _dao.belumTerkirim()) {
      try {
        final balasan = await _api.buatTugasDosen(draf);
        await _dao.simpan(draf.sudahTerkirim(balasan.idServer ?? 0));
        berhasil++;
      } on ApiException {
        break;
      }
    }
    return berhasil;
  }
}
