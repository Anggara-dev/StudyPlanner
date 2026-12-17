import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/catatan.dart';
import '../state/catatan_state.dart';
import '../state/settings_state.dart';
import '../utils/format.dart';
import '../widgets/keadaan_kosong.dart';
import 'catatan_detail_page.dart';

/// Daftar catatan dengan filter per mata kuliah.
class CatatanPage extends StatelessWidget {
  const CatatanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _FilterMataKuliah(),
        Expanded(child: _DaftarCatatan()),
      ],
    );
  }
}

class _FilterMataKuliah extends StatelessWidget {
  const _FilterMataKuliah();

  @override
  Widget build(BuildContext context) {
    // Consumer: chip filter dibangun ulang saat daftar atau filter berubah.
    return Consumer<CatatanState>(
      builder: (context, state, _) {
        final daftar = state.daftarMataKuliah;
        if (daftar.isEmpty) return const SizedBox.shrink();

        void pilih(String? mataKuliah) {
          // read: hanya memanggil aksi, tidak perlu mendengarkan perubahan.
          context.read<CatatanState>().setFilter(mataKuliah);
          context.read<SettingsState>().setMataKuliahTerakhir(mataKuliah);
        }

        return SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: const Key('filter_semua'),
                  label: const Text('Semua'),
                  selected: state.filter == null,
                  onSelected: (_) => pilih(null),
                ),
              ),
              for (final mk in daftar)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(mk),
                    selected: state.filter == mk,
                    onSelected: (_) => pilih(mk),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DaftarCatatan extends StatelessWidget {
  const _DaftarCatatan();

  @override
  Widget build(BuildContext context) {
    // watch: daftar perlu dibangun ulang setiap kali catatan berubah.
    final daftar = context.watch<CatatanState>().tampil;
    if (daftar.isEmpty) {
      return const KeadaanKosong(
        ikon: Icons.sticky_note_2_outlined,
        judul: 'Belum ada catatan',
        keterangan: 'Tekan tombol + untuk menulis catatan kuliah.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: daftar.length,
      itemBuilder: (context, i) => _KartuCatatan(catatan: daftar[i]),
    );
  }
}

class _KartuCatatan extends StatelessWidget {
  const _KartuCatatan({required this.catatan});

  final Catatan catatan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        key: Key('catatan_${catatan.id}'),
        title: Text(catatan.judul,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${catatan.mataKuliah} · ${formatTanggal(catatan.diubah)}\n'
          '${catatan.isi}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: catatan.penting ? 'Hapus tanda penting' : 'Tandai penting',
          icon: Icon(catatan.penting ? Icons.star : Icons.star_border,
              color: catatan.penting ? scheme.primary : null),
          onPressed: () =>
              context.read<CatatanState>().togglePenting(catatan.id),
        ),
        // Passing data: object Catatan dikirim ke halaman detail.
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CatatanDetailPage(catatan: catatan))),
      ),
    );
  }
}
