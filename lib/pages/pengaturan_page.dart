import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_state.dart';
import '../utils/app_info.dart';

/// Pengaturan aplikasi: mode gelap dan informasi preferensi.
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('switch_mode_gelap'),
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            subtitle: const Text('Ubah tema terang atau gelap'),
            value: settings.modeGelap,
            onChanged: (v) => context.read<SettingsState>().setModeGelap(v),
          ),
          ListTile(
            leading: const Icon(Icons.filter_alt_outlined),
            title: const Text('Mata kuliah terakhir dipilih'),
            subtitle: Text(settings.mataKuliahTerakhir ?? 'Semua'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versi aplikasi'),
            subtitle: Text(versiAplikasi),
          ),
        ],
      ),
    );
  }
}
