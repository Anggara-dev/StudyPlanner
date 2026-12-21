import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas.dart';
import '../state/catatan_state.dart';
import '../state/jadwal_state.dart';
import '../state/tugas_state.dart';
import '../utils/format.dart';
import '../utils/id_generator.dart';
import '../widgets/saran_mata_kuliah.dart';

/// Form tambah atau edit tugas. [awal] null berarti tugas baru.
class TugasFormPage extends StatefulWidget {
  const TugasFormPage({super.key, this.awal, this.judulAwal});

  final Tugas? awal;

  /// Judul bawaan untuk tugas baru, misalnya disalin dari tugas dosen.
  final String? judulAwal;

  @override
  State<TugasFormPage> createState() => _TugasFormPageState();
}

class _TugasFormPageState extends State<TugasFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _mataKuliah;
  late DateTime _tenggat;
  late bool _selesai;

  bool get _edit => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _judul = TextEditingController(text: a?.judul ?? widget.judulAwal ?? '');
    _mataKuliah = TextEditingController(text: a?.mataKuliah ?? '');
    final besok = DateTime.now().add(const Duration(days: 1));
    _tenggat = a?.tenggat ?? DateTime(besok.year, besok.month, besok.day, 23, 59);
    _selesai = a?.selesai ?? false;
  }

  @override
  void dispose() {
    _judul.dispose();
    _mataKuliah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tenggat,
      firstDate: DateTime(sekarang.year - 1),
      lastDate: DateTime(sekarang.year + 2),
    );
    if (tanggal == null || !mounted) return;
    setState(() => _tenggat = DateTime(tanggal.year, tanggal.month,
        tanggal.day, _tenggat.hour, _tenggat.minute));
  }

  Future<void> _pilihJam() async {
    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_tenggat),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (jam == null) return;
    setState(() => _tenggat = DateTime(
        _tenggat.year, _tenggat.month, _tenggat.day, jam.hour, jam.minute));
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<TugasState>();
    final tugas = Tugas(
      id: widget.awal?.id ?? buatId(),
      judul: _judul.text.trim(),
      mataKuliah: _mataKuliah.text.trim(),
      tenggat: _tenggat,
      selesai: _selesai,
    );
    _edit ? state.ubah(tugas) : state.tambah(tugas);
    Navigator.of(context).pop();
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('"${widget.awal!.judul}" akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    context.read<TugasState>().hapus(widget.awal!.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final saran = {
      ...context.read<JadwalState>().daftarMataKuliah,
      ...context.read<CatatanState>().daftarMataKuliah,
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(_edit ? 'Edit Tugas' : 'Tugas Baru'),
        actions: [
          if (_edit)
            IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: _hapus),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('input_judul_tugas'),
              controller: _judul,
              decoration: const InputDecoration(labelText: 'Judul tugas'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('input_mk_tugas'),
              controller: _mataKuliah,
              decoration:
                  const InputDecoration(labelText: 'Mata kuliah (opsional)'),
            ),
            SaranMataKuliah(saran: saran, controller: _mataKuliah),
            const SizedBox(height: 16),
            Text('Tenggat', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pilih_tanggal_tenggat'),
                    onPressed: _pilihTanggal,
                    icon: const Icon(Icons.event),
                    label: Text(formatTanggal(_tenggat)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pilih_jam_tenggat'),
                    onPressed: _pilihJam,
                    icon: const Icon(Icons.schedule),
                    label: Text(formatJam(_tenggat)),
                  ),
                ),
              ],
            ),
            if (_edit)
              SwitchListTile(
                key: const Key('switch_selesai'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Sudah selesai'),
                value: _selesai,
                onChanged: (v) => setState(() => _selesai = v),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('simpan_tugas'),
              onPressed: _simpan,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
