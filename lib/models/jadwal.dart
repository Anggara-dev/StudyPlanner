/// Satu slot jadwal kuliah mingguan.
class Jadwal {
  const Jadwal({
    required this.id,
    required this.mataKuliah,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruang,
  });

  final String id;
  final String mataKuliah;

  /// 1 = Senin ... 7 = Minggu (sama dengan DateTime.weekday).
  final int hari;

  /// Format "HH:mm".
  final String jamMulai;
  final String jamSelesai;
  final String ruang;

  /// Jam mulai dalam menit sejak 00:00, dipakai untuk pengurutan.
  int get menitMulai => _keMenit(jamMulai);
  int get menitSelesai => _keMenit(jamSelesai);

  static int _keMenit(String jam) {
    final bagian = jam.split(':');
    if (bagian.length != 2) return 0;
    return (int.tryParse(bagian[0]) ?? 0) * 60 + (int.tryParse(bagian[1]) ?? 0);
  }

  Jadwal copyWith({
    String? mataKuliah,
    int? hari,
    String? jamMulai,
    String? jamSelesai,
    String? ruang,
  }) {
    return Jadwal(
      id: id,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      hari: hari ?? this.hari,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      ruang: ruang ?? this.ruang,
    );
  }

  /// Bentuk baris tabel SQLite `jadwal`.
  Map<String, Object?> toMap() => {
        'id': id,
        'mata_kuliah': mataKuliah,
        'hari': hari,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'ruang': ruang,
      };

  factory Jadwal.fromMap(Map<String, Object?> map) => Jadwal(
        id: map['id'] as String,
        mataKuliah: map['mata_kuliah'] as String? ?? '',
        hari: map['hari'] as int? ?? 1,
        jamMulai: map['jam_mulai'] as String? ?? '00:00',
        jamSelesai: map['jam_selesai'] as String? ?? '00:00',
        ruang: map['ruang'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is Jadwal &&
      other.id == id &&
      other.mataKuliah == mataKuliah &&
      other.hari == hari &&
      other.jamMulai == jamMulai &&
      other.jamSelesai == jamSelesai &&
      other.ruang == ruang;

  @override
  int get hashCode =>
      Object.hash(id, mataKuliah, hari, jamMulai, jamSelesai, ruang);
}
