import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:study_planner/models/catatan.dart';
import 'package:study_planner/models/jadwal.dart';
import 'package:study_planner/models/tugas.dart';
import 'package:study_planner/storage/app_database.dart';

import '../helpers/penyimpanan_uji.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = await bukaDatabaseUji();
  });

  tearDown(() async {
    await database.tutup();
  });

  group('AppDatabase', () {
    test('skema versi 2 membuat tabel catatan, jadwal, tugas, dan tugas_dosen',
        () async {
      final baris = await database.db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = ? ORDER BY name",
        ['table'],
      );
      final tabel = baris.map((b) => b['name']).toList();

      expect(AppDatabase.versi, 2);
      expect(tabel,
          containsAll(['catatan', 'jadwal', 'tugas', 'tugas_dosen']));
    });

    test('data contoh hanya dimasukkan saat database pertama dibuat', () async {
      final dir = await Directory.systemTemp.createTemp('study_planner_');
      final lokasi = p.join(dir.path, 'uji.db');
      final sekarang = DateTime(2026, 12, 17, 9);

      var db = await bukaDatabaseUji(
        path: lokasi,
        isiContoh: true,
        jam: () => sekarang,
      );
      expect(await db.catatan.semua(), hasLength(3));
      expect(await db.jadwal.semua(), hasLength(5));
      expect(await db.tugas.semua(), hasLength(4));

      await db.catatan.hapus('c1');
      await db.tutup();

      db = await bukaDatabaseUji(
        path: lokasi,
        isiContoh: true,
        jam: () => sekarang,
      );
      expect(
        await db.catatan.semua(),
        hasLength(2),
        reason: 'data contoh tidak dimasukkan ulang saat dibuka lagi',
      );
      await db.tutup();
      await dir.delete(recursive: true);
    });
  });

  group('CatatanDao', () {
    final catatan = Catatan(
      id: 'c1',
      judul: 'Provider',
      isi: 'watch vs read',
      mataKuliah: 'Pemrograman Mobile',
      diubah: DateTime(2026, 12, 17, 9),
    );

    test('tambah, cari, ubah, dan hapus (CRUD)', () async {
      await database.catatan.tambah(catatan);
      expect(await database.catatan.cari('c1'), catatan);

      final diubah = catatan.copyWith(
        judul: 'Provider (revisi)',
        penting: true,
      );
      await database.catatan.ubah(diubah);
      expect(await database.catatan.cari('c1'), diubah);

      await database.catatan.hapus('c1');
      expect(await database.catatan.cari('c1'), isNull);
    });

    test('baris baru ditandai belum tersinkron ke Firestore', () async {
      await database.catatan.tambah(catatan);
      final baris = await database.db.query(
        'catatan',
        columns: ['sinkron'],
        where: 'id = ?',
        whereArgs: ['c1'],
      );
      expect(baris.single['sinkron'], 0);
    });

    test(
      'nilai berisi kutip tidak bisa membobol query (SQL injection)',
      () async {
        await database.catatan.tambah(catatan);
        expect(await database.catatan.cari("x' OR '1'='1"), isNull);

        final aneh = catatan.copyWith(judul: "Robert'); DROP TABLE catatan;--");
        await database.catatan.ubah(aneh);
        expect((await database.catatan.cari('c1'))!.judul, aneh.judul);
        expect(await database.catatan.semua(), hasLength(1));
      },
    );
  });

  group('JadwalDao', () {
    test('semua jadwal terurut hari lalu jam mulai', () async {
      const kamisSiang = Jadwal(
        id: 'j1',
        mataKuliah: 'RPL',
        hari: 4,
        jamMulai: '13:00',
        jamSelesai: '15:00',
        ruang: 'R. 301',
      );
      const kamisPagi = Jadwal(
        id: 'j2',
        mataKuliah: 'Basis Data',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        ruang: 'R. 204',
      );
      const senin = Jadwal(
        id: 'j3',
        mataKuliah: 'PM',
        hari: 1,
        jamMulai: '10:30',
        jamSelesai: '12:00',
        ruang: 'Lab 1',
      );
      for (final j in [kamisSiang, kamisPagi, senin]) {
        await database.jadwal.tambah(j);
      }

      final hasil = await database.jadwal.semua();
      expect(hasil.map((j) => j.id), ['j3', 'j2', 'j1']);

      await database.jadwal.ubah(senin.copyWith(ruang: 'Lab 2'));
      expect((await database.jadwal.cari('j3'))!.ruang, 'Lab 2');
    });
  });

  group('TugasDao', () {
    test('status selesai dan tenggat tersimpan', () async {
      final tenggat = DateTime(2026, 12, 20, 23, 59);
      final tugas = Tugas(id: 't1', judul: 'Laporan', tenggat: tenggat);
      await database.tugas.tambah(tugas);

      await database.tugas.ubah(tugas.copyWith(selesai: true));
      final tersimpan = await database.tugas.cari('t1');

      expect(tersimpan!.selesai, isTrue);
      expect(tersimpan.tenggat, tenggat);

      await database.tugas.hapus('t1');
      expect(await database.tugas.semua(), isEmpty);
    });
  });
}
