import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/catatan.dart';
import 'package:study_planner/models/tugas.dart';
import 'package:study_planner/state/catatan_state.dart';
import 'package:study_planner/state/tugas_state.dart';

Catatan _catatan(String id, String mk, {bool penting = false, int jam = 0}) =>
    Catatan(
      id: id,
      judul: 'Catatan $id',
      isi: '',
      mataKuliah: mk,
      penting: penting,
      diubah: DateTime(2026, 12, 1, jam),
    );

void main() {
  group('CatatanState', () {
    test('filter per mata kuliah dan catatan penting di atas', () {
      final state = CatatanState(awal: [
        _catatan('a', 'Basis Data', jam: 9),
        _catatan('b', 'Pemrograman Mobile', jam: 8),
        _catatan('c', 'Basis Data', penting: true, jam: 7),
      ]);

      expect(state.semua.first.id, 'c');
      expect(state.daftarMataKuliah, ['Basis Data', 'Pemrograman Mobile']);

      var notifikasi = 0;
      state.addListener(() => notifikasi++);
      state.setFilter('Basis Data');

      expect(state.tampil.map((c) => c.id), ['c', 'a']);
      expect(notifikasi, 1);
    });

    test('filter direset bila mata kuliahnya tidak lagi dipakai', () {
      final state = CatatanState(awal: [_catatan('a', 'Basis Data')]);
      state.setFilter('Basis Data');
      state.hapus('a');
      expect(state.filter, isNull);
    });

    test('filter direset bila catatan terakhirnya pindah mata kuliah', () {
      final state = CatatanState(awal: [
        _catatan('a', 'Basis Data'),
        _catatan('b', 'Pemrograman Mobile'),
      ]);
      state.setFilter('Basis Data');
      state.ubah(state.cari('a')!.copyWith(mataKuliah: 'Jaringan Komputer'));

      expect(state.filter, isNull);
      expect(state.tampil, hasLength(2));
    });

    test('filter tetap aktif bila mata kuliahnya masih dipakai', () {
      final state = CatatanState(awal: [
        _catatan('a', 'Basis Data'),
        _catatan('b', 'Basis Data'),
      ]);
      state.setFilter('Basis Data');
      state.ubah(state.cari('a')!.copyWith(mataKuliah: 'Jaringan Komputer'));

      expect(state.filter, 'Basis Data');
      expect(state.tampil.map((c) => c.id), ['b']);
    });
  });

  group('TugasState', () {
    final sekarang = DateTime(2026, 12, 10, 8);

    test('tandai selesai memindahkan tugas dari filter Belum', () {
      final state = TugasState(
        jam: () => sekarang,
        awal: [
          Tugas(
              id: 't1',
              judul: 'Laporan',
              tenggat: sekarang.add(const Duration(days: 1))),
        ],
      );
      expect(state.tampil, hasLength(1));
      expect(state.mendekatiTenggat, hasLength(1));

      state.toggleSelesai('t1');

      expect(state.tampil, isEmpty);
      expect(state.mendekatiTenggat, isEmpty);
      state.setFilter(FilterTugas.selesai);
      expect(state.tampil.single.selesai, isTrue);
    });
  });
}
