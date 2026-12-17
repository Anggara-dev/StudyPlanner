import 'package:flutter/material.dart';

import '../utils/app_info.dart';
import 'beranda_page.dart';
import 'catatan_form_page.dart';
import 'catatan_page.dart';
import 'jadwal_form_page.dart';
import 'jadwal_page.dart';
import 'pengaturan_page.dart';
import 'tugas_dosen_page.dart';
import 'tugas_form_page.dart';
import 'tugas_page.dart';

/// Kerangka utama: BottomNavigationBar untuk 4 menu utama dan
/// Drawer untuk menu tambahan.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // Indeks tab adalah state lokal UI, jadi cukup memakai setState.
  int _indeks = 0;

  static const _judul = ['StudyPlanner', 'Catatan', 'Jadwal Kuliah', 'Tugas'];

  void _pindahTab(int i) => setState(() => _indeks = i);

  void _buka(Widget halaman) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => halaman));
  }

  Widget? _tombolTambah() {
    switch (_indeks) {
      case 1:
        return FloatingActionButton(
          key: const Key('fab_tambah_catatan'),
          tooltip: 'Tambah catatan',
          onPressed: () => _buka(const CatatanFormPage()),
          child: const Icon(Icons.note_add_outlined),
        );
      case 2:
        return FloatingActionButton(
          key: const Key('fab_tambah_jadwal'),
          tooltip: 'Tambah jadwal',
          onPressed: () => _buka(const JadwalFormPage()),
          child: const Icon(Icons.more_time),
        );
      case 3:
        return FloatingActionButton(
          key: const Key('fab_tambah_tugas'),
          tooltip: 'Tambah tugas',
          onPressed: () => _buka(const TugasFormPage()),
          child: const Icon(Icons.add_task),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_judul[_indeks])),
      drawer: _MenuDrawer(onBuka: _buka),
      body: IndexedStack(
        index: _indeks,
        children: [
          BerandaPage(onLihatTugas: () => _pindahTab(3)),
          const CatatanPage(),
          const JadwalPage(),
          const TugasPage(),
        ],
      ),
      floatingActionButton: _tombolTambah(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indeks,
        onTap: _pindahTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.sticky_note_2_outlined),
              activeIcon: Icon(Icons.sticky_note_2),
              label: 'Catatan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: 'Jadwal'),
          BottomNavigationBarItem(
              icon: Icon(Icons.task_alt_outlined),
              activeIcon: Icon(Icons.task_alt),
              label: 'Tugas'),
        ],
      ),
    );
  }
}

class _MenuDrawer extends StatelessWidget {
  const _MenuDrawer({required this.onBuka});

  final void Function(Widget halaman) onBuka;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    void tutupLaluBuka(Widget halaman) {
      Navigator.of(context).pop();
      onBuka(halaman);
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: scheme.primaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.school, size: 40, color: scheme.onPrimaryContainer),
                const SizedBox(height: 8),
                Text('StudyPlanner',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold)),
                Text('Catatan, jadwal, dan tugas kuliah',
                    style: TextStyle(color: scheme.onPrimaryContainer)),
              ],
            ),
          ),
          ListTile(
            key: const Key('menu_tugas_dosen'),
            leading: const Icon(Icons.cloud_download_outlined),
            title: const Text('Tugas dari Dosen'),
            onTap: () => tutupLaluBuka(const TugasDosenPage()),
          ),
          ListTile(
            key: const Key('menu_pengaturan'),
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Pengaturan'),
            onTap: () => tutupLaluBuka(const PengaturanPage()),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang'),
            onTap: () {
              Navigator.of(context).pop();
              showAboutDialog(
                context: context,
                applicationName: 'StudyPlanner',
                applicationVersion: versiAplikasi,
                applicationIcon: const Icon(Icons.school, size: 40),
                children: const [
                  Text('Proyek Akhir Pemrograman Mobile - Soal A.\n'
                      'Ilmu Komputer, Institut Teknologi Bacharudin '
                      'BJ Habibie.'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
