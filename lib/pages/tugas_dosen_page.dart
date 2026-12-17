import 'package:flutter/material.dart';

import '../widgets/keadaan_kosong.dart';

/// Tugas dari dosen (disimulasikan dengan JSONPlaceholder /todos).
///
/// Tahap 1: kerangka halaman. Tahap 3: GET dan POST melalui ApiService
/// dengan FutureBuilder serta penanganan loading, error, kosong, timeout.
class TugasDosenPage extends StatelessWidget {
  const TugasDosenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas dari Dosen')),
      body: const KeadaanKosong(
        ikon: Icons.cloud_download_outlined,
        judul: 'Segera hadir',
        keterangan: 'Daftar tugas dari dosen akan diambil dari '
            'jsonplaceholder.typicode.com/todos pada Tahap 3.',
      ),
    );
  }
}
