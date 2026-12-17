import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/contoh_data.dart';
import 'package:study_planner/main.dart';
import 'package:study_planner/state/catatan_state.dart';
import 'package:study_planner/state/settings_state.dart';
import 'package:study_planner/storage/preferensi_storage.dart';

import '../helpers/penyimpanan_uji.dart';

void main() {
  setUp(pakaiPreferensiUji);

  testWidgets('switch mode gelap mengganti tema dan tersimpan',
      (tester) async {
    await tester.pumpWidget(StudyPlannerApp(
      settings: SettingsState(penyimpanan: PreferensiStorage()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu_pengaturan')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('switch_mode_gelap')));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(await PreferensiStorage().bacaModeGelap(), isTrue);
  });

  testWidgets('filter mata kuliah terakhir langsung aktif saat dibuka',
      (tester) async {
    final sekarang = DateTime(2026, 12, 17, 9);
    await tester.pumpWidget(StudyPlannerApp(
      catatan: CatatanState(
        awal: contohCatatan(sekarang),
        filterAwal: 'Basis Data',
      ),
    ));
    await tester.tap(find.text('Catatan').last);
    await tester.pumpAndSettle();

    expect(find.text('Normalisasi 3NF'), findsOneWidget);
    expect(find.text('Provider: watch vs read'), findsNothing);
  });
}
