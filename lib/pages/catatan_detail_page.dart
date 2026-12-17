import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/catatan.dart';
import '../state/catatan_state.dart';
import '../utils/format.dart';
import 'catatan_form_page.dart';

/// Detail satu catatan. Menerima object [Catatan] dari halaman daftar.
class CatatanDetailPage extends StatelessWidget {
  const CatatanDetailPage({super.key, required this.catatan});

  final Catatan catatan;

  @override
  Widget build(BuildContext context) {
    // Ambil versi terbaru dari state (bisa sudah diedit); bila sudah
    // dihapus, pakai object yang dikirim agar halaman tidak error.
    final terbaru =
        context.select<CatatanState, Catatan?>((s) => s.cari(catatan.id)) ??
            catatan;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        actions: [
          IconButton(
            tooltip: 'Tandai penting',
            icon: Icon(terbaru.penting ? Icons.star : Icons.star_border),
            onPressed: () =>
                context.read<CatatanState>().togglePenting(terbaru.id),
          ),
          IconButton(
            key: const Key('edit_catatan'),
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => CatatanFormPage(awal: terbaru))),
          ),
          IconButton(
            key: const Key('hapus_catatan'),
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _konfirmasiHapus(context, terbaru),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(terbaru.judul,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                avatar: const Icon(Icons.book_outlined, size: 18),
                label: Text(terbaru.mataKuliah),
              ),
              Chip(
                avatar: const Icon(Icons.update, size: 18),
                label: Text(formatTanggalJam(terbaru.diubah)),
              ),
            ],
          ),
          const Divider(height: 24),
          SelectableText(
            terbaru.isi.isEmpty ? '(Tanpa isi)' : terbaru.isi,
            style: TextStyle(fontSize: 16, color: scheme.onSurface, height: 1.4),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context, Catatan c) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('"${c.judul}" akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              key: const Key('konfirmasi_hapus'),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.read<CatatanState>().hapus(c.id);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
  }
}
