import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jadwal.dart';
import '../models/tugas.dart';
import '../state/catatan_state.dart';
import '../state/jadwal_state.dart';
import '../state/tugas_state.dart';
import '../utils/format.dart';
import 'tugas_form_page.dart';

/// Beranda: ringkasan, jadwal hari ini, dan tugas mendekati tenggat.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key, required this.onLihatTugas});

  /// Dipanggil saat pengguna ingin membuka tab Tugas.
  final VoidCallback onLihatTugas;

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(formatHariTanggal(sekarang),
              style: Theme.of(context).textTheme.titleMedium),
        ),
        const _Ringkasan(),
        _JudulBagian(judul: 'Jadwal Hari Ini'),
        _JadwalHariIni(hari: sekarang.weekday),
        _JudulBagian(
          judul: 'Mendekati Tenggat',
          aksi: TextButton(
              onPressed: onLihatTugas, child: const Text('Lihat semua')),
        ),
        const _TugasMendekati(),
      ],
    );
  }
}

/// Tiga angka ringkasan. Memakai context.select agar hanya ikut
/// dibangun ulang ketika angka yang dipakai berubah.
class _Ringkasan extends StatelessWidget {
  const _Ringkasan();

  @override
  Widget build(BuildContext context) {
    final tugasBelum = context.select<TugasState, int>((s) => s.jumlahBelumSelesai);
    final terlambat = context.select<TugasState, int>((s) => s.jumlahTerlambat);
    final catatanPenting =
        context.select<CatatanState, int>((s) => s.jumlahPenting);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          _KotakAngka(
              key: const Key('ringkasan_tugas'),
              angka: tugasBelum,
              label: 'Tugas aktif',
              ikon: Icons.assignment_outlined),
          _KotakAngka(
              angka: terlambat,
              label: 'Terlambat',
              ikon: Icons.warning_amber_rounded,
              warnaPeringatan: terlambat > 0),
          _KotakAngka(
              angka: catatanPenting,
              label: 'Catatan penting',
              ikon: Icons.star_outline),
        ],
      ),
    );
  }
}

class _KotakAngka extends StatelessWidget {
  const _KotakAngka({
    super.key,
    required this.angka,
    required this.label,
    required this.ikon,
    this.warnaPeringatan = false,
  });

  final int angka;
  final String label;
  final IconData ikon;
  final bool warnaPeringatan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = warnaPeringatan ? scheme.error : scheme.primary;
    return Expanded(
      child: Card(
        margin: const EdgeInsets.all(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(ikon, color: warna),
              const SizedBox(height: 4),
              Text('$angka',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: warna, fontWeight: FontWeight.bold)),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian({required this.judul, this.aksi});

  final String judul;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(judul,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          ?aksi,
        ],
      ),
    );
  }
}

/// Jadwal hari ini memakai Selector: hanya bergantung pada daftar
/// jadwal untuk satu hari.
class _JadwalHariIni extends StatelessWidget {
  const _JadwalHariIni({required this.hari});

  final int hari;

  @override
  Widget build(BuildContext context) {
    return Selector<JadwalState, List<Jadwal>>(
      selector: (_, s) => s.jadwalHari(hari),
      shouldRebuild: (lama, baru) => !_samaIsi(lama, baru),
      builder: (context, daftar, _) {
        if (daftar.isEmpty) {
          return const Card(
            child: ListTile(
              leading: Icon(Icons.free_breakfast_outlined),
              title: Text('Tidak ada kuliah hari ini'),
            ),
          );
        }
        return Column(
          children: [
            for (final j in daftar)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(j.mataKuliah),
                  subtitle: Text('${j.jamMulai} - ${j.jamSelesai} · ${j.ruang}'),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Tugas yang tenggatnya 3 hari ke depan, memakai Consumer.
class _TugasMendekati extends StatelessWidget {
  const _TugasMendekati();

  @override
  Widget build(BuildContext context) {
    return Consumer<TugasState>(
      builder: (context, state, _) {
        final daftar = state.mendekatiTenggat;
        if (daftar.isEmpty) {
          return const Card(
            child: ListTile(
              leading: Icon(Icons.celebration_outlined),
              title: Text('Tidak ada tugas yang mendekati tenggat'),
            ),
          );
        }
        final sekarang = DateTime.now();
        return Column(
          children: [
            for (final t in daftar)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.alarm),
                  title: Text(t.judul),
                  subtitle: Text(
                      '${t.mataKuliah.isEmpty ? '-' : t.mataKuliah} · '
                      '${sisaWaktu(t.tenggat, sekarang)}'),
                  onTap: () => _bukaTugas(context, t),
                ),
              ),
          ],
        );
      },
    );
  }

  void _bukaTugas(BuildContext context, Tugas tugas) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TugasFormPage(awal: tugas)));
  }
}

bool _samaIsi<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
