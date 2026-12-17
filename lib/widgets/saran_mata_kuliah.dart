import 'package:flutter/material.dart';

/// Deretan chip saran mata kuliah; mengisi [controller] saat dipilih.
class SaranMataKuliah extends StatelessWidget {
  const SaranMataKuliah({
    super.key,
    required this.saran,
    required this.controller,
  });

  final List<String> saran;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    if (saran.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 6,
        runSpacing: 0,
        children: [
          for (final mk in saran)
            ActionChip(
              label: Text(mk),
              visualDensity: VisualDensity.compact,
              onPressed: () => controller.text = mk,
            ),
        ],
      ),
    );
  }
}
