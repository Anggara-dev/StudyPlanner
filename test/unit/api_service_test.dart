import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_planner/models/tugas_dosen.dart';
import 'package:study_planner/services/api_service.dart';

import '../helpers/server_palsu.dart';

void main() {
  group('TugasDosen JSON dan SQLite', () {
    test('fromJson, toJson, dan toMap/fromMap konsisten', () {
      final t = TugasDosen.fromJson(const {
        'userId': 1,
        'id': 7,
        'title': 'Kerjakan modul 8',
        'completed': true,
      });

      expect(t.kunci, 'api-7');
      expect(t.idServer, 7);
      expect(t.toJson(),
          {'userId': 1, 'title': 'Kerjakan modul 8', 'completed': true});
      expect(TugasDosen.fromMap(t.toMap()), t);
    });
  });

  group('ApiService', () {
    late ServerPalsu server;

    setUp(() => server = ServerPalsu());

    test('GET /todos mengirim userId dan membaca daftar tugas', () async {
      final hasil = await server.api().ambilTugasDosen();

      expect(hasil.map((t) => t.judul),
          ['delectus aut autem', 'quis ut nam facilis']);
      final request = server.permintaan.single;
      expect(request.url.path, '/todos');
      expect(request.url.queryParameters['userId'], '1');
    });

    test('POST /todos mengirim JSON dan membaca id dari respons 201',
        () async {
      final dibuat = await server.api().buatTugasDosen(
          TugasDosen.draf(kunci: 'lokal-1', judul: 'Resume Bab 2'));

      expect(dibuat.idServer, 201);
      final request = server.permintaan.single;
      expect(request.method, 'POST');
      expect(request.headers['Content-Type'], contains('application/json'));
      expect(jsonDecode(request.body),
          {'userId': 1, 'title': 'Resume Bab 2', 'completed': false});
    });

    test('status selain 200 menjadi ApiException server', () async {
      server.statusGet = 500;
      await expectLater(
        server.api().ambilTugasDosen(),
        throwsA(isA<ApiException>()
            .having((e) => e.jenis, 'jenis', JenisGalatApi.server)
            .having((e) => e.statusCode, 'statusCode', 500)),
      );
    });

    test('server lambat menjadi ApiException timeout', () async {
      server.tundaan = const Duration(milliseconds: 200);
      await expectLater(
        server.api(timeout: const Duration(milliseconds: 20)).ambilTugasDosen(),
        throwsA(isA<ApiException>()
            .having((e) => e.jenis, 'jenis', JenisGalatApi.timeout)),
      );
    });

    test('tanpa koneksi menjadi ApiException offline', () async {
      server.online = false;
      await expectLater(
        server.api().ambilTugasDosen(),
        throwsA(isA<ApiException>()
            .having((e) => e.jenis, 'jenis', JenisGalatApi.offline)),
      );
    });

    test('respons bukan JSON menjadi ApiException format', () async {
      final api = ApiService(
        client: MockClient((_) async => http.Response('<html>', 200)),
        baseUrl: 'https://api.uji',
      );
      await expectLater(
        api.ambilTugasDosen(),
        throwsA(isA<ApiException>()
            .having((e) => e.jenis, 'jenis', JenisGalatApi.format)),
      );
    });
  });
}
