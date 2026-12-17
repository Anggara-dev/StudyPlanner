import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/catatan.dart';
import 'package:study_planner/models/jadwal.dart';
import 'package:study_planner/models/tugas.dart';

void main() {
  group('Model', () {
    test('Catatan toMap lalu fromMap menghasilkan object yang sama', () {
      final c = Catatan(
        id: 'c1',
        judul: 'Provider',
        isi: 'watch dan read',
        mataKuliah: 'Pemrograman Mobile',
        penting: true,
        diubah: DateTime(2026, 12, 1, 10, 30),
      );
      final map = c.toMap();
      expect(map['penting'], 1);
      expect(Catatan.fromMap(map), c);
    });

    test('Jadwal menghitung menit mulai untuk pengurutan', () {
      const j = Jadwal(
        id: 'j1',
        mataKuliah: 'Basis Data',
        hari: 2,
        jamMulai: '10:15',
        jamSelesai: '12:00',
        ruang: 'R. 204',
      );
      expect(j.menitMulai, 615);
      expect(Jadwal.fromMap(j.toMap()), j);
    });

    test('Tugas terlambat dan mendekati tenggat', () {
      final sekarang = DateTime(2026, 12, 10, 8);
      final besok = Tugas(
          id: 't1', judul: 'A', tenggat: sekarang.add(const Duration(days: 1)));
      final lewat = Tugas(
          id: 't2',
          judul: 'B',
          tenggat: sekarang.subtract(const Duration(hours: 1)));
      final jauh = Tugas(
          id: 't3', judul: 'C', tenggat: sekarang.add(const Duration(days: 7)));

      expect(besok.mendekatiTenggat(sekarang), isTrue);
      expect(lewat.terlambat(sekarang), isTrue);
      expect(lewat.mendekatiTenggat(sekarang), isFalse);
      expect(jauh.mendekatiTenggat(sekarang), isFalse);
      expect(besok.copyWith(selesai: true).mendekatiTenggat(sekarang), isFalse);
    });
  });
}
