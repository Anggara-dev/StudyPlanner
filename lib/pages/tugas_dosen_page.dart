import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas_dosen.dart';
import '../services/api_service.dart';
import '../services/tugas_dosen_repository.dart';
import '../widgets/keadaan_kosong.dart';
import 'tugas_form_page.dart';

/// Tugas dari dosen (JSONPlaceholder `/todos`).
///
/// Memakai FutureBuilder dengan empat kondisi: memuat, error/timeout,
/// kosong, dan berisi data. Saat offline, data cache SQLite ditampilkan
/// dengan banner mode offline.
class TugasDosenPage extends StatefulWidget {
  const TugasDosenPage({super.key});

  @override
  State<TugasDosenPage> createState() => _TugasDosenPageState();
}

class _TugasDosenPageState extends State<TugasDosenPage> {
  late final TugasDosenRepository _repo;

  // Future disimpan di State agar request tidak diulang setiap build.
  late Future<HasilTugasDosen> _future;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _repo = context.read<TugasDosenRepository>();
    _future = _repo.muat();
  }

  Future<void> _muatUlang() async {
    final future = _repo.muat();
    // Blok { } agar closure setState tidak mengembalikan Future.
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _buatTugas() async {
    final judul = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogTugasBaru(),
    );
    if (judul == null || !mounted) return;

    setState(() => _mengirim = true);
    final hasil = await _repo.buat(judul);
    if (!mounted) return;
    setState(() {
      _mengirim = false;
      _future = _repo.bacaCache(dariCache: !hasil.terkirim);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(hasil.terkirim
          ? 'Berhasil (201). Tugas dibuat dengan id ${hasil.tugas.idServer}.'
          : '${hasil.galat?.pesan ?? 'Gagal mengirim.'} '
              'Tugas disimpan sebagai draf dan dikirim ulang saat online.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas dari Dosen'),
        actions: [
          IconButton(
            key: const Key('muat_ulang_tugas_dosen'),
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _muatUlang,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab_buat_tugas_dosen'),
        onPressed: _mengirim ? null : _buatTugas,
        icon: _mengirim
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.add),
        label: Text(_mengirim ? 'Mengirim...' : 'Buat tugas'),
      ),
      body: FutureBuilder<HasilTugasDosen>(
        future: _future,
        builder: (context, snapshot) {
          final hasil = snapshot.data;
          final memuat = snapshot.connectionState != ConnectionState.done;

          // 1. Loading pertama kali.
          if (hasil == null && memuat) return const _Memuat();
          // 2. Error atau timeout tanpa cache.
          if (hasil == null) {
            return _TampilanGalat(
              galat: snapshot.error,
              onCobaLagi: _muatUlang,
            );
          }
          return Column(
            children: [
              if (memuat) const LinearProgressIndicator(),
              if (hasil.dariCache)
                _BannerOffline(galat: hasil.galat, onCobaLagi: _muatUlang),
              if (hasil.jumlahBelumTerkirim > 0)
                _InfoDraf(
                    jumlah: hasil.jumlahBelumTerkirim, onKirim: _muatUlang),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _muatUlang,
                  // 3. Kosong, atau 4. berisi data.
                  child: hasil.daftar.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 80),
                          KeadaanKosong(
                            ikon: Icons.inbox_outlined,
                            judul: 'Belum ada tugas dari dosen',
                            keterangan: 'Tarik ke bawah untuk memuat ulang.',
                          ),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 96),
                          itemCount: hasil.daftar.length,
                          itemBuilder: (context, i) =>
                              _KartuTugasDosen(tugas: hasil.daftar[i]),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(key: Key('memuat_tugas_dosen')),
          SizedBox(height: 12),
          Text('Mengambil tugas dari dosen...'),
        ],
      ),
    );
  }
}

class _TampilanGalat extends StatelessWidget {
  const _TampilanGalat({required this.galat, required this.onCobaLagi});

  final Object? galat;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    final api = galat is ApiException ? galat as ApiException : null;
    final ikon = switch (api?.jenis) {
      JenisGalatApi.timeout => Icons.timer_off_outlined,
      JenisGalatApi.offline => Icons.wifi_off,
      _ => Icons.error_outline,
    };
    final judul = switch (api?.jenis) {
      JenisGalatApi.timeout => 'Waktu habis',
      JenisGalatApi.offline => 'Tidak ada koneksi',
      _ => 'Gagal memuat tugas',
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(judul, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              api?.pesan ?? 'Terjadi kesalahan: $galat',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('coba_lagi_tugas_dosen'),
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerOffline extends StatelessWidget {
  const _BannerOffline({required this.galat, required this.onCobaLagi});

  final ApiException? galat;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: scheme.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode offline: menampilkan data tersimpan',
                key: const Key('banner_offline'),
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onCobaLagi, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

class _InfoDraf extends StatelessWidget {
  const _InfoDraf({required this.jumlah, required this.onKirim});

  final int jumlah;
  final VoidCallback onKirim;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(
          children: [
            Icon(Icons.outbox_outlined, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text('$jumlah tugas belum terkirim',
                  style: TextStyle(color: scheme.onSecondaryContainer)),
            ),
            TextButton(
              key: const Key('kirim_ulang_draf'),
              onPressed: onKirim,
              child: const Text('Kirim sekarang'),
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuTugasDosen extends StatelessWidget {
  const _KartuTugasDosen({required this.tugas});

  final TugasDosen tugas;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String keterangan;
    if (!tugas.terkirim) {
      keterangan = 'Draf · belum terkirim';
    } else if (tugas.dibuatLokal) {
      keterangan = 'Dibuat dari aplikasi · id ${tugas.idServer}';
    } else {
      keterangan = 'Tugas #${tugas.idServer} · '
          '${tugas.selesai ? 'Selesai' : 'Belum selesai'}';
    }

    return Card(
      child: ListTile(
        key: Key('tugas_dosen_${tugas.kunci}'),
        leading: Icon(
          !tugas.terkirim
              ? Icons.schedule_send_outlined
              : tugas.selesai
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
          color: tugas.selesai ? scheme.primary : scheme.outline,
        ),
        title: Text(tugas.judul),
        subtitle: Text(
          keterangan,
          style: TextStyle(color: tugas.terkirim ? null : scheme.tertiary),
        ),
        trailing: IconButton(
          tooltip: 'Salin ke Tugas saya',
          icon: const Icon(Icons.add_task),
          // Passing data: judul tugas dosen dikirim ke form tugas pribadi.
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TugasFormPage(judulAwal: tugas.judul))),
        ),
      ),
    );
  }
}

class _DialogTugasBaru extends StatefulWidget {
  const _DialogTugasBaru();

  @override
  State<_DialogTugasBaru> createState() => _DialogTugasBaruState();
}

class _DialogTugasBaruState extends State<_DialogTugasBaru> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_judul.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Buat tugas dosen'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('input_judul_tugas_dosen'),
          controller: _judul,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Judul tugas'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
          onFieldSubmitted: (_) => _kirim(),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        FilledButton(
          key: const Key('kirim_tugas_dosen'),
          onPressed: _kirim,
          child: const Text('Kirim'),
        ),
      ],
    );
  }
}
