import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:study_planner/models/catatan.dart';
import 'package:study_planner/services/api_service.dart';
import 'package:study_planner/services/tugas_dosen_repository.dart';
import 'package:study_planner/storage/app_database.dart';

import '../helpers/penyimpanan_uji.dart';
import '../helpers/server_palsu.dart';

void main() {
  late AppDatabase database;
  late ServerPalsu server;
  late TugasDosenRepository repo;

  setUp(() async {
    database = await bukaDatabaseUji();
    server = ServerPalsu();
    repo = TugasDosenRepository(api: server.api(), dao: database.tugasDosen);
  });

  tearDown(() => database.tutup());

  group('TugasDosenRepository (offline-first)', () {
    test('online: hasil GET disimpan ke cache SQLite', () async {
      final hasil = await repo.muat();

      expect(hasil.dariCache, isFalse);
      expect(hasil.daftar, hasLength(2));
      expect(await database.tugasDosen.semua(), hasLength(2));
    });

    test('offline: menampilkan cache terakhir dengan tanda dariCache',
        () async {
      await repo.muat();
      server.online = false;

      final hasil = await repo.muat();

      expect(hasil.dariCache, isTrue);
      expect(hasil.galat?.jenis, JenisGalatApi.offline);
      expect(hasil.daftar.map((t) => t.judul), contains('delectus aut autem'));
    });

    test('offline tanpa cache: error diteruskan ke FutureBuilder', () async {
      server.online = false;
      await expectLater(repo.muat(), throwsA(isA<ApiException>()));
    });

    test('tugas dibuat saat offline menjadi draf lalu terkirim saat online',
        () async {
      server.online = false;
      final hasilBuat = await repo.buat('Laporan Proyek Akhir');

      expect(hasilBuat.terkirim, isFalse);
      expect(await database.tugasDosen.belumTerkirim(), hasLength(1));

      server.online = true;
      final hasil = await repo.muat();

      // Draf ikut dikirim (POST) dan tidak hilang walau cache server diganti.
      expect(hasil.jumlahBelumTerkirim, 0);
      final draf = hasil.daftar.firstWhere((t) => t.dibuatLokal);
      expect(draf.judul, 'Laporan Proyek Akhir');
      expect(draf.idServer, 201);
      expect(server.permintaan.where((r) => r.method == 'POST'), hasLength(2));
    });

    test('tugas dibuat saat online langsung terkirim dengan id 201', () async {
      final hasilBuat = await repo.buat('Kuis Bab 3');

      expect(hasilBuat.terkirim, isTrue);
      expect(hasilBuat.tugas.idServer, 201);
    });
  });

  test('database versi 1 (Tahap 2) naik ke versi 2 tanpa kehilangan data',
      () async {
    final dir = await Directory.systemTemp.createTemp('study_planner_mig_');
    final lokasi = p.join(dir.path, 'lama.db');

    // Buat database persis seperti build Tahap 2 (hanya migrasi versi 1).
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final lama = await databaseFactory.openDatabase(lokasi,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            for (final sql in AppDatabase.migrasi.first) {
              await db.execute(sql);
            }
          },
        ));
    await lama.insert('catatan', Catatan(
      id: 'c1',
      judul: 'Catatan lama',
      isi: '',
      mataKuliah: 'Basis Data',
      diubah: DateTime(2026, 12, 18),
    ).toMap());
    await lama.close();

    final baru = await bukaDatabaseUji(path: lokasi);
    expect(await baru.db.getVersion(), 2);
    expect((await baru.catatan.semua()).single.judul, 'Catatan lama');
    expect(await baru.tugasDosen.semua(), isEmpty);
    await baru.tutup();
    await dir.delete(recursive: true);
  });
}
