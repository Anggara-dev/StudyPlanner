import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/catatan.dart';
import '../state/catatan_state.dart';
import '../state/jadwal_state.dart';
import '../utils/id_generator.dart';
import '../widgets/saran_mata_kuliah.dart';

/// Form tambah atau edit catatan. [awal] null berarti catatan baru.
class CatatanFormPage extends StatefulWidget {
  const CatatanFormPage({super.key, this.awal});

  final Catatan? awal;

  @override
  State<CatatanFormPage> createState() => _CatatanFormPageState();
}

class _CatatanFormPageState extends State<CatatanFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _mataKuliah;
  late final TextEditingController _isi;
  late bool _penting;

  bool get _edit => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    // Catatan baru memakai filter mata kuliah yang sedang aktif.
    final filter = context.read<CatatanState>().filter;
    _judul = TextEditingController(text: a?.judul ?? '');
    _mataKuliah = TextEditingController(text: a?.mataKuliah ?? filter ?? '');
    _isi = TextEditingController(text: a?.isi ?? '');
    _penting = a?.penting ?? false;
  }

  @override
  void dispose() {
    _judul.dispose();
    _mataKuliah.dispose();
    _isi.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<CatatanState>();
    final catatan = Catatan(
      id: widget.awal?.id ?? buatId(),
      judul: _judul.text.trim(),
      isi: _isi.text.trim(),
      mataKuliah: _mataKuliah.text.trim(),
      penting: _penting,
      diubah: DateTime.now(),
    );
    _edit ? state.ubah(catatan) : state.tambah(catatan);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Saran mata kuliah dari catatan dan jadwal yang sudah ada.
    final saran = {
      ...context.read<CatatanState>().daftarMataKuliah,
      ...context.read<JadwalState>().daftarMataKuliah,
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Catatan' : 'Catatan Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('input_judul_catatan'),
              controller: _judul,
              decoration: const InputDecoration(labelText: 'Judul'),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('input_mk_catatan'),
              controller: _mataKuliah,
              decoration: const InputDecoration(labelText: 'Mata kuliah'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mata kuliah wajib diisi'
                  : null,
            ),
            SaranMataKuliah(
              saran: saran,
              controller: _mataKuliah,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('input_isi_catatan'),
              controller: _isi,
              decoration: const InputDecoration(
                  labelText: 'Isi catatan', alignLabelWithHint: true),
              minLines: 6,
              maxLines: 12,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('switch_penting'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Tandai penting'),
              value: _penting,
              onChanged: (v) => setState(() => _penting = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('simpan_catatan'),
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
