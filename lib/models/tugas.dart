/// Tugas kuliah dengan tenggat dan status selesai.
class Tugas {
  const Tugas({
    required this.id,
    required this.judul,
    this.mataKuliah = '',
    required this.tenggat,
    this.selesai = false,
  });

  /// Batas "mendekati tenggat" yang dipakai di Beranda dan daftar tugas.
  static const Duration batasMendekati = Duration(days: 3);

  final String id;
  final String judul;
  final String mataKuliah;
  final DateTime tenggat;
  final bool selesai;

  /// Belum selesai dan tenggatnya sudah lewat.
  bool terlambat(DateTime sekarang) => !selesai && tenggat.isBefore(sekarang);

  /// Belum selesai dan tenggatnya dalam [batas] ke depan.
  bool mendekatiTenggat(DateTime sekarang,
      {Duration batas = batasMendekati}) {
    if (selesai || tenggat.isBefore(sekarang)) return false;
    return tenggat.difference(sekarang) <= batas;
  }

  Tugas copyWith({
    String? judul,
    String? mataKuliah,
    DateTime? tenggat,
    bool? selesai,
  }) {
    return Tugas(
      id: id,
      judul: judul ?? this.judul,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      tenggat: tenggat ?? this.tenggat,
      selesai: selesai ?? this.selesai,
    );
  }

  /// Bentuk baris tabel SQLite `tugas`.
  Map<String, Object?> toMap() => {
        'id': id,
        'judul': judul,
        'mata_kuliah': mataKuliah,
        'tenggat': tenggat.millisecondsSinceEpoch,
        'selesai': selesai ? 1 : 0,
      };

  factory Tugas.fromMap(Map<String, Object?> map) => Tugas(
        id: map['id'] as String,
        judul: map['judul'] as String? ?? '',
        mataKuliah: map['mata_kuliah'] as String? ?? '',
        tenggat:
            DateTime.fromMillisecondsSinceEpoch(map['tenggat'] as int? ?? 0),
        selesai: (map['selesai'] as int? ?? 0) == 1,
      );

  @override
  bool operator ==(Object other) =>
      other is Tugas &&
      other.id == id &&
      other.judul == judul &&
      other.mataKuliah == mataKuliah &&
      other.tenggat == tenggat &&
      other.selesai == selesai;

  @override
  int get hashCode => Object.hash(id, judul, mataKuliah, tenggat, selesai);
}
