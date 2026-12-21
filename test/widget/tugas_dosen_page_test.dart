import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/pages/tugas_dosen_page.dart';
import 'package:study_planner/services/api_service.dart';
import 'package:study_planner/services/tugas_dosen_repository.dart';

import '../helpers/repo_tugas_dosen_palsu.dart';

Widget _halaman(RepoTugasDosenPalsu repo) =>
    Provider<TugasDosenRepository>.value(
      value: repo,
      child: const MaterialApp(home: TugasDosenPage()),
    );

void main() {
  late RepoTugasDosenPalsu repo;

  setUp(() => repo = RepoTugasDosenPalsu());

  testWidgets('loading lalu menampilkan daftar dari API', (tester) async {
    await tester.pumpWidget(_halaman(repo));

    expect(find.byKey(const Key('memuat_tugas_dosen')), findsOneWidget);

    repo.selesaikan(const HasilTugasDosen(daftar: tugasContoh));
    await tester.pumpAndSettle();

    expect(find.text('delectus aut autem'), findsOneWidget);
    expect(find.text('Tugas #2 · Selesai'), findsOneWidget);
    expect(find.byKey(const Key('banner_offline')), findsNothing);
  });

  testWidgets('timeout menampilkan pesan dan tombol Coba lagi',
      (tester) async {
    await tester.pumpWidget(_halaman(repo));
    repo.gagalkan(const ApiException.timeout());
    await tester.pumpAndSettle();

    expect(find.text('Waktu habis'), findsOneWidget);

    await tester.tap(find.byKey(const Key('coba_lagi_tugas_dosen')));
    await tester.pump();
    expect(repo.jumlahMuat, 2);

    repo.selesaikan(const HasilTugasDosen(daftar: tugasContoh));
    await tester.pumpAndSettle();
    expect(find.text('quis ut nam facilis'), findsOneWidget);
  });

  testWidgets('daftar kosong menampilkan keadaan kosong', (tester) async {
    await tester.pumpWidget(_halaman(repo));
    repo.selesaikan(const HasilTugasDosen(daftar: []));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada tugas dari dosen'), findsOneWidget);
  });

  testWidgets('offline: cache tampil dengan banner dan draf baru tersimpan',
      (tester) async {
    await tester.pumpWidget(_halaman(repo));
    repo.selesaikan(const HasilTugasDosen(
      daftar: tugasContoh,
      dariCache: true,
      galat: ApiException.offline(),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('banner_offline')), findsOneWidget);

    await tester.tap(find.byKey(const Key('fab_buat_tugas_dosen')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('input_judul_tugas_dosen')), 'Laporan akhir');
    await tester.tap(find.byKey(const Key('kirim_tugas_dosen')));
    await tester.pumpAndSettle();

    expect(find.text('Laporan akhir'), findsOneWidget);
    expect(find.text('Draf · belum terkirim'), findsOneWidget);
    expect(find.text('1 tugas belum terkirim'), findsOneWidget);
    expect(find.textContaining('disimpan sebagai draf'), findsOneWidget);
  });
}
