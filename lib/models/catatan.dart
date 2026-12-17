/// Catatan kuliah milik pengguna.
class Catatan {
  const Catatan({
    required this.id,
    required this.judul,
    required this.isi,
    required this.mataKuliah,
    this.penting = false,
    required this.diubah,
  });

  final String id;
  final String judul;
  final String isi;
  final String mataKuliah;
  final bool penting;
  final DateTime diubah;

  Catatan copyWith({
    String? judul,
    String? isi,
    String? mataKuliah,
    bool? penting,
    DateTime? diubah,
  }) {
    return Catatan(
      id: id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      penting: penting ?? this.penting,
      diubah: diubah ?? this.diubah,
    );
  }

  /// Bentuk baris tabel SQLite `catatan`.
  Map<String, Object?> toMap() => {
        'id': id,
        'judul': judul,
        'isi': isi,
        'mata_kuliah': mataKuliah,
        'penting': penting ? 1 : 0,
        'diubah': diubah.millisecondsSinceEpoch,
      };

  factory Catatan.fromMap(Map<String, Object?> map) => Catatan(
        id: map['id'] as String,
        judul: map['judul'] as String? ?? '',
        isi: map['isi'] as String? ?? '',
        mataKuliah: map['mata_kuliah'] as String? ?? '',
        penting: (map['penting'] as int? ?? 0) == 1,
        diubah: DateTime.fromMillisecondsSinceEpoch(map['diubah'] as int? ?? 0),
      );

  @override
  bool operator ==(Object other) =>
      other is Catatan &&
      other.id == id &&
      other.judul == judul &&
      other.isi == isi &&
      other.mataKuliah == mataKuliah &&
      other.penting == penting &&
      other.diubah == diubah;

  @override
  int get hashCode => Object.hash(id, judul, isi, mataKuliah, penting, diubah);
}
