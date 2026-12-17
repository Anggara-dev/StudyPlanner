import 'package:flutter/material.dart';

/// Tampilan saat daftar kosong.
class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    this.keterangan,
  });

  final IconData ikon;
  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: scheme.outline),
            const SizedBox(height: 12),
            Text(judul,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            if (keterangan != null) ...[
              const SizedBox(height: 4),
              Text(keterangan!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}
