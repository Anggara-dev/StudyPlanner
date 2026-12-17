import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jadwal.dart';
import '../state/catatan_state.dart';
import '../state/jadwal_state.dart';
import '../utils/format.dart';
import '../utils/id_generator.dart';
import '../widgets/saran_mata_kuliah.dart';

/// Form tambah atau edit jadwal kuliah. [awal] null berarti jadwal baru.
class JadwalFormPage extends StatefulWidget {
  const JadwalFormPage({super.key, this.awal});

  final Jadwal? awal;

  @override
  State<JadwalFormPage> createState() => _JadwalFormPageState();
}

class _JadwalFormPageState extends State<JadwalFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mataKuliah;
  late final TextEditingController _ruang;
  late int _hari;
  late TimeOfDay _mulai;
  late TimeOfDay _selesai;
  String? _pesanJam;

  bool get _edit => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _mataKuliah = TextEditingController(text: a?.mataKuliah ?? '');
    _ruang = TextEditingController(text: a?.ruang ?? '');
    _hari = a?.hari ?? DateTime.now().weekday;
    _mulai = _keTime(a?.jamMulai ?? '08:00');
    _selesai = _keTime(a?.jamSelesai ?? '10:00');
  }

  @override
  void dispose() {
    _mataKuliah.dispose();
    _ruang.dispose();
    super.dispose();
  }

  static TimeOfDay _keTime(String jam) {
    final b = jam.split(':');
    return TimeOfDay(
        hour: int.tryParse(b.first) ?? 0,
        minute: int.tryParse(b.length > 1 ? b[1] : '0') ?? 0);
  }

  static String _keString(TimeOfDay t) =>
      '${duaDigit(t.hour)}:${duaDigit(t.minute)}';

  Future<void> _pilihJam({required bool mulai}) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: mulai ? _mulai : _selesai,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null) return;
    setState(() {
      if (mulai) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
      _pesanJam = null;
    });
  }

  void _simpan() {
    final valid = _formKey.currentState!.validate();
    final menitMulai = _mulai.hour * 60 + _mulai.minute;
    final menitSelesai = _selesai.hour * 60 + _selesai.minute;
    if (menitSelesai <= menitMulai) {
      setState(() => _pesanJam = 'Jam selesai harus setelah jam mulai');
      return;
    }
    if (!valid) return;

    final state = context.read<JadwalState>();
    final jadwal = Jadwal(
      id: widget.awal?.id ?? buatId(),
      mataKuliah: _mataKuliah.text.trim(),
      hari: _hari,
      jamMulai: _keString(_mulai),
      jamSelesai: _keString(_selesai),
      ruang: _ruang.text.trim(),
    );
    _edit ? state.ubah(jadwal) : state.tambah(jadwal);
    Navigator.of(context).pop();
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('Jadwal "${widget.awal!.mataKuliah}" akan dihapus.'),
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
    context.read<JadwalState>().hapus(widget.awal!.id);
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
        title: Text(_edit ? 'Edit Jadwal' : 'Jadwal Baru'),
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
              key: const Key('input_mk_jadwal'),
              controller: _mataKuliah,
              decoration: const InputDecoration(labelText: 'Mata kuliah'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mata kuliah wajib diisi'
                  : null,
            ),
            SaranMataKuliah(saran: saran, controller: _mataKuliah),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              key: const Key('input_hari'),
              initialValue: _hari,
              decoration: const InputDecoration(labelText: 'Hari'),
              items: [
                for (var h = 1; h <= 7; h++)
                  DropdownMenuItem(value: h, child: Text(hariDariNomor(h))),
              ],
              onChanged: (v) => setState(() => _hari = v ?? _hari),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pilih_jam_mulai'),
                    onPressed: () => _pilihJam(mulai: true),
                    icon: const Icon(Icons.schedule),
                    label: Text('Mulai ${_keString(_mulai)}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pilih_jam_selesai'),
                    onPressed: () => _pilihJam(mulai: false),
                    icon: const Icon(Icons.schedule_outlined),
                    label: Text('Selesai ${_keString(_selesai)}'),
                  ),
                ),
              ],
            ),
            if (_pesanJam != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(_pesanJam!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12)),
              ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('input_ruang'),
              controller: _ruang,
              decoration: const InputDecoration(labelText: 'Ruang'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ruang wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('simpan_jadwal'),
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
