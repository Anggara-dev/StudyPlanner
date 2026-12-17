import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas.dart';
import '../state/tugas_state.dart';
import '../utils/format.dart';
import '../widgets/keadaan_kosong.dart';
import 'tugas_form_page.dart';

/// Daftar tugas dengan filter status dan centang selesai.
class TugasPage extends StatelessWidget {
  const TugasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _PilihFilter(),
        Expanded(child: _DaftarTugas()),
      ],
    );
  }
}

class _PilihFilter extends StatelessWidget {
  const _PilihFilter();

  @override
  Widget build(BuildContext context) {
    // select: hanya dibangun ulang saat filter berubah.
    final filter = context.select<TugasState, FilterTugas>((s) => s.filter);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: SegmentedButton<FilterTugas>(
        key: const Key('filter_tugas'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: FilterTugas.belum, label: Text('Belum')),
          ButtonSegment(value: FilterTugas.selesai, label: Text('Selesai')),
          ButtonSegment(value: FilterTugas.semua, label: Text('Semua')),
        ],
        selected: {filter},
        onSelectionChanged: (pilihan) =>
            context.read<TugasState>().setFilter(pilihan.first),
      ),
    );
  }
}

class _DaftarTugas extends StatelessWidget {
  const _DaftarTugas();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TugasState>();
    final daftar = state.tampil;
    if (daftar.isEmpty) {
      return KeadaanKosong(
        ikon: Icons.task_alt,
        judul: state.filter == FilterTugas.selesai
            ? 'Belum ada tugas yang selesai'
            : 'Tidak ada tugas',
        keterangan: 'Tekan tombol + untuk menambah tugas.',
      );
    }
    final sekarang = DateTime.now();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: daftar.length,
      itemBuilder: (context, i) =>
          _KartuTugas(tugas: daftar[i], sekarang: sekarang),
    );
  }
}

class _KartuTugas extends StatelessWidget {
  const _KartuTugas({required this.tugas, required this.sekarang});

  final Tugas tugas;
  final DateTime sekarang;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final terlambat = tugas.terlambat(sekarang);
    final dekat = tugas.mendekatiTenggat(sekarang);
    final warnaWaktu = terlambat
        ? scheme.error
        : dekat
            ? Colors.orange.shade800
            : scheme.onSurfaceVariant;

    return Card(
      child: ListTile(
        key: Key('tugas_${tugas.id}'),
        leading: Checkbox(
          key: Key('cek_${tugas.id}'),
          value: tugas.selesai,
          onChanged: (_) =>
              context.read<TugasState>().toggleSelesai(tugas.id),
        ),
        title: Text(
          tugas.judul,
          style: tugas.selesai
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.onSurfaceVariant)
              : null,
        ),
        subtitle: Text.rich(
          TextSpan(children: [
            if (tugas.mataKuliah.isNotEmpty)
              TextSpan(text: '${tugas.mataKuliah}\n'),
            TextSpan(
              text: tugas.selesai
                  ? 'Tenggat ${formatTanggalJam(tugas.tenggat)}'
                  : sisaWaktu(tugas.tenggat, sekarang),
              style: TextStyle(
                  color: tugas.selesai ? null : warnaWaktu,
                  fontWeight: dekat || terlambat ? FontWeight.w600 : null),
            ),
          ]),
        ),
        isThreeLine: tugas.mataKuliah.isNotEmpty,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => TugasFormPage(awal: tugas))),
      ),
    );
  }
}
