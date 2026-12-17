import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/main.dart';

void main() {
  testWidgets('BottomNavigationBar berpindah ke tab Catatan dan Tugas',
      (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Hari Ini'), findsOneWidget);

    await tester.tap(find.text('Catatan').last);
    await tester.pumpAndSettle();
    expect(find.text('Provider: watch vs read'), findsOneWidget);

    await tester.tap(find.text('Tugas').last);
    await tester.pumpAndSettle();
    expect(find.text('Laporan Praktikum 12'), findsOneWidget);
  });

  testWidgets('Detail catatan menerima object dari daftar', (tester) async {
    await tester.pumpWidget(const StudyPlannerApp());
    await tester.tap(find.text('Catatan').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Normalisasi 3NF'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Catatan'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);
  });
}
