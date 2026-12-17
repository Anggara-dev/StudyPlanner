import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/contoh_data.dart';
import 'pages/main_shell.dart';
import 'state/catatan_state.dart';
import 'state/jadwal_state.dart';
import 'state/settings_state.dart';
import 'state/tugas_state.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const StudyPlannerApp());
}

/// Akar aplikasi: seluruh state Provider dipasang di atas MaterialApp.
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key, this.sekarang});

  /// Waktu acuan data contoh; dapat diisi saat pengujian.
  final DateTime? sekarang;

  @override
  Widget build(BuildContext context) {
    final waktu = sekarang ?? DateTime.now();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsState()),
        ChangeNotifierProvider(
            create: (_) => CatatanState(awal: contohCatatan(waktu))),
        ChangeNotifierProvider(
            create: (_) => JadwalState(awal: contohJadwal(waktu))),
        ChangeNotifierProvider(
            create: (_) => TugasState(awal: contohTugas(waktu))),
      ],
      // Selector: MaterialApp hanya dibangun ulang saat mode tema berubah.
      child: Selector<SettingsState, ThemeMode>(
        selector: (_, s) => s.themeMode,
        builder: (_, themeMode, _) => MaterialApp(
          title: 'StudyPlanner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.terang(),
          darkTheme: AppTheme.gelap(),
          themeMode: themeMode,
          home: const MainShell(),
        ),
      ),
    );
  }
}
