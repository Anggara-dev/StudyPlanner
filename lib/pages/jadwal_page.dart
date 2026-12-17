import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jadwal.dart';
import '../state/jadwal_state.dart';
import '../utils/format.dart';
import '../widgets/keadaan_kosong.dart';
import 'jadwal_form_page.dart';

/// Jadwal kuliah mingguan, dikelompokkan per hari.
class JadwalPage extends StatelessWidget {
  const JadwalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<JadwalState>();
    final hariIni = DateTime.now().weekday;

    if (state.jumlah == 0) {
      return const KeadaanKosong(
        ikon: Icons.calendar_month_outlined,
        judul: 'Belum ada jadwal',
        keterangan: 'Tekan tombol + untuk menambah jadwal kuliah.',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final hari in state.hariTerisi) ...[
          _JudulHari(hari: hari, hariIni: hari == hariIni),
          for (final j in state.jadwalHari(hari)) _KartuJadwal(jadwal: j),
        ],
      ],
    );
  }
}

class _JudulHari extends StatelessWidget {
  const _JudulHari({required this.hari, required this.hariIni});

  final int hari;
  final bool hariIni;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Text(hariDariNomor(hari),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: hariIni ? scheme.primary : null)),
          if (hariIni) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Hari ini',
                  style: TextStyle(
                      fontSize: 12, color: scheme.onPrimaryContainer)),
            ),
          ],
        ],
      ),
    );
  }
}

class _KartuJadwal extends StatelessWidget {
  const _KartuJadwal({required this.jadwal});

  final Jadwal jadwal;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        key: Key('jadwal_${jadwal.id}'),
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(jadwal.jamMulai,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(jadwal.jamSelesai, style: const TextStyle(fontSize: 12)),
          ],
        ),
        title: Text(jadwal.mataKuliah),
        subtitle: Text(jadwal.ruang),
        trailing: const Icon(Icons.chevron_right),
        // Passing data: object Jadwal dikirim ke form edit.
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => JadwalFormPage(awal: jadwal))),
      ),
    );
  }
}
