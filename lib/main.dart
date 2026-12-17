import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/contoh_data.dart';
import 'pages/main_shell.dart';
import 'state/catatan_state.dart';
import 'state/jadwal_state.dart';
import 'state/settings_state.dart';
import 'state/tugas_state.dart';
import 'storage/app_database.dart';
import 'storage/preferensi_storage.dart';
import 'utils/app_theme.dart';

/// Membuka penyimpanan lokal dulu, lalu menjalankan aplikasi.
///
/// Data dibaca dari SQLite dan shared_preferences sebelum frame pertama,
/// sehingga catatan, jadwal, tugas, tema, dan filter terakhir langsung
/// tampil seperti saat aplikasi terakhir ditutup, termasuk saat offline.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.buka();
  final settings = await SettingsState.muat(PreferensiStorage());

  runApp(StudyPlannerApp(
    settings: settings,
    catatan: await CatatanState.muat(database.catatan,
        filterAwal: settings.mataKuliahTerakhir),
    jadwal: await JadwalState.muat(database.jadwal),
    tugas: await TugasState.muat(database.tugas),
  ));
}

/// Akar aplikasi: seluruh state Provider dipasang di atas MaterialApp.
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({
    super.key,
    this.sekarang,
    this.settings,
    this.catatan,
    this.jadwal,
    this.tugas,
  });

  /// Waktu acuan data contoh; dapat diisi saat pengujian.
  final DateTime? sekarang;

  /// State yang sudah dimuat dari penyimpanan oleh [main].
  ///
  /// Bila dikosongkan (misalnya pada widget test), dipakai state di
  /// memori berisi data contoh sehingga test tidak membutuhkan SQLite.
  final SettingsState? settings;
  final CatatanState? catatan;
  final JadwalState? jadwal;
  final TugasState? tugas;

  @override
  Widget build(BuildContext context) {
    final waktu = sekarang ?? DateTime.now();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settings ?? SettingsState()),
        ChangeNotifierProvider(
            create: (_) =>
                catatan ?? CatatanState(awal: contohCatatan(waktu))),
        ChangeNotifierProvider(
            create: (_) => jadwal ?? JadwalState(awal: contohJadwal(waktu))),
        ChangeNotifierProvider(
            create: (_) => tugas ?? TugasState(awal: contohTugas(waktu))),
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
