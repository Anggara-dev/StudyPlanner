import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:study_planner/models/catatan.dart';
import 'package:study_planner/models/jadwal.dart';
import 'package:study_planner/models/tugas.dart';
import 'package:study_planner/state/catatan_state.dart';
import 'package:study_planner/state/jadwal_state.dart';
import 'package:study_planner/state/settings_state.dart';
import 'package:study_planner/state/tugas_state.dart';
import 'package:study_planner/storage/preferensi_storage.dart';

import '../helpers/penyimpanan_uji.dart';

/// Test bahwa perubahan lewat state benar-benar tersimpan: database
/// ditutup lalu dibuka lagi, seperti aplikasi yang ditutup lalu dibuka.
void main() {
  late Directory dir;
  late String lokasi;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('study_planner_state_');
    lokasi = p.join(dir.path, 'uji.db');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('catatan yang ditambah lewat CatatanState tetap ada setelah dibuka lagi',
      () async {
    var db = await bukaDatabaseUji(path: lokasi);
    final state = await CatatanState.muat(db.catatan);
    await state.tambah(Catatan(
      id: 'c1',
      judul: 'Normalisasi',
      isi: '1NF, 2NF, 3NF',
      mataKuliah: 'Basis Data',
      diubah: DateTime(2026, 12, 17, 9),
    ));
    await state.togglePenting('c1');
    await db.tutup();

    db = await bukaDatabaseUji(path: lokasi);
    final dibukaLagi = await CatatanState.muat(db.catatan);
    expect(dibukaLagi.jumlah, 1);
    expect(dibukaLagi.semua.single.judul, 'Normalisasi');
    expect(dibukaLagi.semua.single.penting, isTrue);
    await db.tutup();
  });

  test('ubah jadwal, tandai tugas selesai, dan hapus tersimpan ke SQLite',
      () async {
    var db = await bukaDatabaseUji(path: lokasi);
    final jadwal = await JadwalState.muat(db.jadwal);
    final tugas = await TugasState.muat(db.tugas);

    const j = Jadwal(
        id: 'j1', mataKuliah: 'Basis Data', hari: 2, jamMulai: '10:00',
        jamSelesai: '12:30', ruang: 'R. 204');
    await jadwal.tambah(j);
    await jadwal.ubah(j.copyWith(ruang: 'Lab 3'));

    await tugas.tambah(
        Tugas(id: 't1', judul: 'ERD', tenggat: DateTime(2026, 12, 20)));
    await tugas.tambah(
        Tugas(id: 't2', judul: 'Resume', tenggat: DateTime(2026, 12, 21)));
    await tugas.toggleSelesai('t1');
    await tugas.hapus('t2');
    await db.tutup();

    db = await bukaDatabaseUji(path: lokasi);
    expect((await JadwalState.muat(db.jadwal)).semua.single.ruang, 'Lab 3');
    final tugasLagi = await TugasState.muat(db.tugas);
    expect(tugasLagi.semua.map((t) => t.id), ['t1']);
    expect(tugasLagi.semua.single.selesai, isTrue);
    await db.tutup();
  });

  test('filter terakhir hanya dipulihkan bila mata kuliahnya masih ada', () {
    final catatan = [
      Catatan(
          id: 'c1',
          judul: 'OSI',
          isi: '',
          mataKuliah: 'Jaringan Komputer',
          diubah: DateTime(2026, 12, 17)),
    ];

    expect(
        CatatanState(awal: catatan, filterAwal: 'Jaringan Komputer').filter,
        'Jaringan Komputer');
    expect(CatatanState(awal: catatan, filterAwal: 'Fisika').filter, isNull);
  });

  test('SettingsState memuat dan menyimpan preferensi', () async {
    pakaiPreferensiUji();
    final settings = await SettingsState.muat(PreferensiStorage());
    expect(settings.modeGelap, isFalse);

    await settings.setModeGelap(true);
    await settings.setMataKuliahTerakhir('Basis Data');

    final dibukaLagi = await SettingsState.muat(PreferensiStorage());
    expect(dibukaLagi.modeGelap, isTrue);
    expect(dibukaLagi.mataKuliahTerakhir, 'Basis Data');
  });
}
