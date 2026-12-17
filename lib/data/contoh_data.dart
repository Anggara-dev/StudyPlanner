import '../models/catatan.dart';
import '../models/jadwal.dart';
import '../models/tugas.dart';

/// Data contoh agar navigasi dan tampilan dapat langsung dicoba.
///
/// Dipakai di dua tempat: dimasukkan ke SQLite satu kali saat database
/// pertama kali dibuat (AppDatabase.buka), dan sebagai data awal di memori
/// saat StudyPlannerApp dijalankan tanpa penyimpanan, misalnya pada test.

List<Catatan> contohCatatan(DateTime sekarang) => [
      Catatan(
        id: 'c1',
        judul: 'Provider: watch vs read',
        isi: 'watch dipakai di build agar widget ikut berubah, '
            'read dipakai di callback seperti onPressed.',
        mataKuliah: 'Pemrograman Mobile',
        penting: true,
        diubah: sekarang.subtract(const Duration(hours: 3)),
      ),
      Catatan(
        id: 'c2',
        judul: 'Normalisasi 3NF',
        isi: 'Setiap atribut non-kunci hanya bergantung pada kunci utama.',
        mataKuliah: 'Basis Data',
        diubah: sekarang.subtract(const Duration(days: 1)),
      ),
      Catatan(
        id: 'c3',
        judul: 'Model OSI',
        isi: 'Physical, Data Link, Network, Transport, Session, '
            'Presentation, Application.',
        mataKuliah: 'Jaringan Komputer',
        diubah: sekarang.subtract(const Duration(days: 2)),
      ),
    ];

List<Jadwal> contohJadwal(DateTime sekarang) => [
      const Jadwal(
        id: 'j1',
        mataKuliah: 'Pemrograman Mobile',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '10:30',
        ruang: 'Lab Komputer 1',
      ),
      const Jadwal(
        id: 'j2',
        mataKuliah: 'Basis Data',
        hari: 2,
        jamMulai: '10:00',
        jamSelesai: '12:30',
        ruang: 'R. 204',
      ),
      const Jadwal(
        id: 'j3',
        mataKuliah: 'Jaringan Komputer',
        hari: 3,
        jamMulai: '13:00',
        jamSelesai: '15:30',
        ruang: 'Lab Jaringan',
      ),
      const Jadwal(
        id: 'j4',
        mataKuliah: 'Rekayasa Perangkat Lunak',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '10:30',
        ruang: 'R. 301',
      ),
      // Selalu ada satu jadwal pada hari ini agar Beranda tidak kosong.
      Jadwal(
        id: 'j5',
        mataKuliah: 'Pemrograman Mobile (Praktikum)',
        hari: sekarang.weekday,
        jamMulai: '15:30',
        jamSelesai: '17:10',
        ruang: 'Lab Komputer 2',
      ),
    ];

List<Tugas> contohTugas(DateTime sekarang) => [
      Tugas(
        id: 't1',
        judul: 'Laporan Praktikum 12',
        mataKuliah: 'Pemrograman Mobile',
        tenggat: sekarang.add(const Duration(days: 1)),
      ),
      Tugas(
        id: 't2',
        judul: 'ERD Sistem Perpustakaan',
        mataKuliah: 'Basis Data',
        tenggat: sekarang.add(const Duration(days: 2, hours: 4)),
      ),
      Tugas(
        id: 't3',
        judul: 'Konfigurasi VLAN di Packet Tracer',
        mataKuliah: 'Jaringan Komputer',
        tenggat: sekarang.add(const Duration(days: 6)),
      ),
      Tugas(
        id: 't4',
        judul: 'Resume Bab 1 SDLC',
        mataKuliah: 'Rekayasa Perangkat Lunak',
        tenggat: sekarang.subtract(const Duration(days: 2)),
        selesai: true,
      ),
    ];
