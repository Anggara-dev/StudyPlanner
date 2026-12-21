import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/tugas_dosen.dart';

/// Jenis kegagalan saat memanggil API.
enum JenisGalatApi { timeout, offline, server, format }

/// Kegagalan API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.jenis, this.pesan, {this.statusCode});

  const ApiException.timeout()
      : this(JenisGalatApi.timeout,
            'Waktu habis: server tidak merespons. Periksa koneksi lalu coba lagi.');

  const ApiException.offline()
      : this(JenisGalatApi.offline,
            'Tidak ada koneksi internet.');

  final JenisGalatApi jenis;
  final String pesan;
  final int? statusCode;

  @override
  String toString() => 'ApiException($jenis, $statusCode): $pesan';
}

/// Akses REST API tugas dari dosen (JSONPlaceholder `/todos`).
///
/// [client] dan [timeout] dapat diganti saat pengujian, misalnya dengan
/// `MockClient` dari package:http/testing.dart.
class ApiService {
  ApiService({
    http.Client? client,
    this.baseUrl = 'https://jsonplaceholder.typicode.com',
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  static const _headerJson = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  /// GET `/todos?userId=...`: daftar tugas dari dosen.
  Future<List<TugasDosen>> ambilTugasDosen({int userId = 1}) async {
    final uri = Uri.parse('$baseUrl/todos')
        .replace(queryParameters: {'userId': '$userId'});
    final response = await _kirim(() => _client.get(uri, headers: _headerJson));

    if (response.statusCode != 200) {
      throw _galatServer(response.statusCode, 'mengambil tugas');
    }
    final data = _decode(response.body);
    if (data is! List) {
      throw const ApiException(
          JenisGalatApi.format, 'Format data dari server tidak dikenali.');
    }
    return data
        .map((item) => TugasDosen.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST `/todos`: membuat tugas baru. Server membalas 201 beserta id.
  Future<TugasDosen> buatTugasDosen(TugasDosen tugas) async {
    final response = await _kirim(() => _client.post(
          Uri.parse('$baseUrl/todos'),
          headers: _headerJson,
          body: jsonEncode(tugas.toJson()),
        ));

    if (response.statusCode != 201) {
      throw _galatServer(response.statusCode, 'membuat tugas');
    }
    final data = _decode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const ApiException(
          JenisGalatApi.format, 'Format data dari server tidak dikenali.');
    }
    return TugasDosen.fromJson(data);
  }

  /// Menjalankan request dengan batas waktu dan menerjemahkan error
  /// jaringan menjadi [ApiException].
  Future<http.Response> _kirim(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException.timeout();
    } on SocketException {
      throw const ApiException.offline();
    } on http.ClientException {
      throw const ApiException.offline();
    }
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const ApiException(
          JenisGalatApi.format, 'Data dari server bukan JSON yang valid.');
    }
  }

  ApiException _galatServer(int status, String aksi) => ApiException(
        JenisGalatApi.server,
        'Gagal $aksi: server membalas HTTP $status.',
        statusCode: status,
      );
}
