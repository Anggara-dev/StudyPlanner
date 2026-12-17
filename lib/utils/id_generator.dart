import 'dart:math';

final Random _acak = Random();

/// Membuat id unik berbasis waktu + angka acak.
///
/// Id berupa String agar dapat dipakai sebagai primary key SQLite
/// sekaligus id dokumen Firestore pada tahap berikutnya.
String buatId() {
  final waktu = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final acak = _acak.nextInt(1 << 20).toRadixString(36).padLeft(4, '0');
  return '$waktu$acak';
}
