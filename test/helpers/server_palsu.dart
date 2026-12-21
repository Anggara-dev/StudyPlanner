import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_planner/services/api_service.dart';

/// Server JSONPlaceholder palsu untuk test (fake), tanpa internet.
///
/// Atur [online] untuk mensimulasikan mode offline, dan [tundaan] untuk
/// mensimulasikan server lambat (timeout).
class ServerPalsu {
  bool online = true;
  Duration tundaan = Duration.zero;
  int statusGet = 200;

  /// Request yang diterima, untuk diperiksa di test.
  final List<http.Request> permintaan = [];

  /// Isi `/todos?userId=1` yang dikembalikan GET.
  List<Map<String, Object?>> todos = [
    {'userId': 1, 'id': 1, 'title': 'delectus aut autem', 'completed': false},
    {'userId': 1, 'id': 2, 'title': 'quis ut nam facilis', 'completed': true},
  ];

  late final http.Client client = MockClient((request) async {
    permintaan.add(request);
    if (tundaan > Duration.zero) await Future<void>.delayed(tundaan);
    if (!online) throw const SocketException('Failed host lookup');

    if (request.method == 'GET') {
      return http.Response(jsonEncode(todos), statusGet,
          headers: {'content-type': 'application/json'});
    }
    if (request.method == 'POST') {
      // Seperti JSONPlaceholder: body dikembalikan dengan id 201.
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body, 'id': 201}), 201,
          headers: {'content-type': 'application/json'});
    }
    return http.Response('Not found', 404);
  });

  ApiService api({Duration timeout = const Duration(seconds: 2)}) =>
      ApiService(client: client, baseUrl: 'https://api.uji', timeout: timeout);
}
