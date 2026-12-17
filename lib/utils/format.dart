/// Helper format tanggal dan waktu berbahasa Indonesia.
///
/// Dibuat sendiri (tanpa package intl) agar tidak perlu inisialisasi locale.
library;

/// Nama hari, indeks 0 = Senin (sesuai DateTime.weekday - 1).
const List<String> namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Nama hari dari nomor hari 1 (Senin) sampai 7 (Minggu).
String hariDariNomor(int hari) => namaHari[(hari - 1).clamp(0, 6)];

String duaDigit(int n) => n.toString().padLeft(2, '0');

String formatTanggal(DateTime d) =>
    '${d.day} ${namaBulan[d.month - 1]} ${d.year}';

String formatJam(DateTime d) => '${duaDigit(d.hour)}:${duaDigit(d.minute)}';

String formatTanggalJam(DateTime d) => '${formatTanggal(d)}, ${formatJam(d)}';

/// Tanggal lengkap dengan nama hari, misalnya "Kamis, 17 Des 2026".
String formatHariTanggal(DateTime d) =>
    '${hariDariNomor(d.weekday)}, ${formatTanggal(d)}';

/// Teks sisa waktu menuju tenggat, dihitung per hari kalender.
String sisaWaktu(DateTime tenggat, DateTime sekarang) {
  final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final hariTenggat = DateTime(tenggat.year, tenggat.month, tenggat.day);
  final selisihHari = hariTenggat.difference(hariIni).inDays;
  if (tenggat.isBefore(sekarang)) {
    return selisihHari == 0
        ? 'Terlambat hari ini'
        : 'Terlambat ${-selisihHari} hari';
  }
  if (selisihHari == 0) return 'Hari ini, ${formatJam(tenggat)}';
  if (selisihHari == 1) return 'Besok, ${formatJam(tenggat)}';
  return '$selisihHari hari lagi';
}
