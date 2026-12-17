import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/storage/preferensi_storage.dart';

import '../helpers/penyimpanan_uji.dart';

void main() {
  setUp(pakaiPreferensiUji);

  test('nilai bawaan: tema terang dan filter Semua', () async {
    final preferensi = PreferensiStorage();

    expect(await preferensi.bacaModeGelap(), isFalse);
    expect(await preferensi.bacaMataKuliahTerakhir(), isNull);
  });

  test('mode gelap dan mata kuliah terakhir tersimpan', () async {
    await PreferensiStorage().simpanModeGelap(true);
    await PreferensiStorage().simpanMataKuliahTerakhir('Basis Data');

    final dibacaUlang = PreferensiStorage();
    expect(await dibacaUlang.bacaModeGelap(), isTrue);
    expect(await dibacaUlang.bacaMataKuliahTerakhir(), 'Basis Data');
  });

  test('menyimpan null menghapus mata kuliah terakhir', () async {
    final preferensi = PreferensiStorage();
    await preferensi.simpanMataKuliahTerakhir('Basis Data');
    await preferensi.simpanMataKuliahTerakhir(null);

    expect(await preferensi.bacaMataKuliahTerakhir(), isNull);
  });
}
