import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

Future<({int statusCode, String body})> _sendJsonPost(
  Uri uri, {
  Map<String, String>? headers,
  required Map<String, dynamic> body,
}) async {
  final HttpClient client = HttpClient();
  try {
    final HttpClientRequest request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    headers?.forEach((String key, String value) {
      request.headers.set(key, value);
    });
    request.write(jsonEncode(body));
    final HttpClientResponse response = await request.close();
    final String responseBody = await utf8.decodeStream(response);
    return (statusCode: response.statusCode, body: responseBody);
  } finally {
    client.close(force: true);
  }
}

void main() {
  test('allows exactly 1 hold and returns 409 Conflict for concurrent duplicate requests', () async {
    const String baseUrl = 'http://localhost:8080/v1';

    final ({int statusCode, String body}) loginRes = await _sendJsonPost(
      Uri.parse('$baseUrl/auth/login'),
      body: <String, dynamic>{
        'identifier': '0903842190',
        'password': 'Player@123',
      },
    );
    expect(loginRes.statusCode, 200);
    final Map<String, dynamic> loginJson =
        jsonDecode(loginRes.body) as Map<String, dynamic>;
    final String token = loginJson['accessToken'] as String;

    final DateTime testDate = DateTime.now().add(const Duration(days: 5));
    final String playDate =
        '${testDate.year}-${testDate.month.toString().padLeft(2, '0')}-${testDate.day.toString().padLeft(2, '0')}';

    final Map<String, dynamic> holdPayload = <String, dynamic>{
      'venueId': 'court_phu_tho_arena',
      'playDate': playDate,
      'slots': <Map<String, dynamic>>[
        <String, dynamic>{
          'courtId': '33333333-3333-3333-3333-333333333101',
          'startHour': 18,
        },
      ],
    };

    final List<({int statusCode, String body})> results = await Future.wait(
      List<Future<({int statusCode, String body})>>.generate(
        5,
        (_) => _sendJsonPost(
          Uri.parse('$baseUrl/bookings/hold'),
          headers: <String, String>{'Authorization': 'Bearer $token'},
          body: holdPayload,
        ),
      ),
    );

    final int createdCount =
        results.where((({int statusCode, String body}) r) => r.statusCode == 201).length;
    final int conflictCount =
        results.where((({int statusCode, String body}) r) => r.statusCode == 409).length;

    expect(createdCount, 1);
    expect(conflictCount, 4);
  });
}
