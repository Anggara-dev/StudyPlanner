/// Tugas dari dosen, disimulasikan dengan resource `/todos` JSONPlaceholder.
///
/// Satu object dipakai untuk tiga bentuk data:
/// - JSON dari/ke API ([TugasDosen.fromJson], [toJson]),
/// - baris tabel SQLite `tugas_dosen` ([TugasDosen.fromMap], [toMap]),
/// - draf yang dibuat di aplikasi tetapi belum terkirim ([terkirim] false).
class TugasDosen {
  const TugasDosen({
    required this.kunci,
    this.idServer,
    required this.userId,
    required this.judul,
    this.selesai = false,
    this.dibuatLokal = false,
    this.terkirim = true,
  });

  /// Draf baru yang dibuat dari aplikasi dan belum dikirim ke server.
  factory TugasDosen.draf({
    required String kunci,
    required String judul,
    int userId = 1,
  }) =>
      TugasDosen(
        kunci: kunci,
        userId: userId,
        judul: judul,
        dibuatLokal: true,
        terkirim: false,
      );

  /// Primary key lokal. Data dari server memakai `api-<id>`; draf memakai
  /// id buatan aplikasi, karena JSONPlaceholder selalu membalas POST
  /// dengan id yang sama (201) sehingga id server tidak bisa jadi kunci.
  final String kunci;

  /// Id dari server; null bila belum pernah terkirim.
  final int? idServer;
  final int userId;
  final String judul;
  final bool selesai;

  /// True bila dibuat dari aplikasi (bukan hasil GET).
  final bool dibuatLokal;

  /// False bila masih menunggu dikirim (dibuat saat offline atau gagal).
  final bool terkirim;

  static String kunciServer(int id) => 'api-$id';

  factory TugasDosen.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    return TugasDosen(
      kunci: kunciServer(id),
      idServer: id,
      userId: json['userId'] as int? ?? 1,
      judul: json['title'] as String? ?? '',
      selesai: json['completed'] as bool? ?? false,
    );
  }

  /// Body JSON untuk POST. `id` tidak dikirim karena ditentukan server.
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': judul,
        'completed': selesai,
      };

  /// Bentuk baris tabel SQLite `tugas_dosen`.
  Map<String, Object?> toMap() => {
        'kunci': kunci,
        'id_server': idServer,
        'user_id': userId,
        'judul': judul,
        'selesai': selesai ? 1 : 0,
        'dibuat_lokal': dibuatLokal ? 1 : 0,
        'terkirim': terkirim ? 1 : 0,
      };

  factory TugasDosen.fromMap(Map<String, Object?> map) => TugasDosen(
        kunci: map['kunci'] as String,
        idServer: map['id_server'] as int?,
        userId: map['user_id'] as int? ?? 1,
        judul: map['judul'] as String? ?? '',
        selesai: (map['selesai'] as int? ?? 0) == 1,
        dibuatLokal: (map['dibuat_lokal'] as int? ?? 0) == 1,
        terkirim: (map['terkirim'] as int? ?? 1) == 1,
      );

  /// Menandai draf sudah diterima server dengan id [id].
  TugasDosen sudahTerkirim(int id) => TugasDosen(
        kunci: kunci,
        idServer: id,
        userId: userId,
        judul: judul,
        selesai: selesai,
        dibuatLokal: dibuatLokal,
        terkirim: true,
      );

  @override
  bool operator ==(Object other) =>
      other is TugasDosen &&
      other.kunci == kunci &&
      other.idServer == idServer &&
      other.userId == userId &&
      other.judul == judul &&
      other.selesai == selesai &&
      other.dibuatLokal == dibuatLokal &&
      other.terkirim == terkirim;

  @override
  int get hashCode => Object.hash(
      kunci, idServer, userId, judul, selesai, dibuatLokal, terkirim);
}
