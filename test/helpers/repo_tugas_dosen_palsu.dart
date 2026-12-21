import 'dart:async';

import 'package:study_planner/models/tugas_dosen.dart';
import 'package:study_planner/services/api_service.dart';
import 'package:study_planner/services/tugas_dosen_repository.dart';

/// Repository palsu untuk widget test: hasil [muat] dikendalikan test
/// lewat Completer, sehingga kondisi loading dapat diamati.
class RepoTugasDosenPalsu implements TugasDosenRepository {
  final List<Completer<HasilTugasDosen>> antrean = [];
  int jumlahMuat = 0;
  List<TugasDosen> cache = [];
  HasilBuatTugas Function(String judul)? saatBuat;

  /// Selesaikan pemanggilan [muat] yang paling akhir.
  void selesaikan(HasilTugasDosen hasil) => antrean.last.complete(hasil);
  void gagalkan(ApiException galat) => antrean.last.completeError(galat);

  @override
  Future<HasilTugasDosen> muat() {
    jumlahMuat++;
    final c = Completer<HasilTugasDosen>();
    antrean.add(c);
    return c.future;
  }

  @override
  Future<HasilTugasDosen> bacaCache({bool dariCache = false}) async =>
      HasilTugasDosen(daftar: cache, dariCache: dariCache);

  @override
  Future<HasilBuatTugas> buat(String judul) async {
    final hasil = saatBuat?.call(judul) ??
        HasilBuatTugas(TugasDosen.draf(kunci: 'lokal-uji', judul: judul),
            galat: const ApiException.offline());
    cache = [hasil.tugas, ...cache];
    return hasil;
  }

  @override
  Future<int> kirimUlangDraf() async => 0;
}

const tugasContoh = [
  TugasDosen(kunci: 'api-1', idServer: 1, userId: 1, judul: 'delectus aut autem'),
  TugasDosen(
      kunci: 'api-2',
      idServer: 2,
      userId: 1,
      judul: 'quis ut nam facilis',
      selesai: true),
];
