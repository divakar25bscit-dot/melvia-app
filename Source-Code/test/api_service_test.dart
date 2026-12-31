import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:melvia/services/api_service.dart';

void main() {
  test('Sends GET, POST, PUT, and DELETE with JSON handling', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      switch (request.method) {
        case 'GET':
          return http.Response('{"id":7,"name":"Ada"}', 200);
        case 'POST':
          return http.Response('{"created":true}', 201);
        case 'PUT':
          return http.Response('{"updated":true}', 200);
        case 'DELETE':
          return http.Response('', 204);
        default:
          return http.Response('Unsupported method', 405);
      }
    });
    final api = ApiService(
      baseUri: Uri.parse('https://api.example.test/v1'),
      client: client,
      defaultHeaders: const {'x-client': 'melvia'},
    );
    addTearDown(api.dispose);

    final user = await api.get<Map<String, Object?>>(
      'users/7',
      queryParameters: const {'active': 'true'},
      decode: (json) => Map<String, Object?>.from(json! as Map),
    );
    final created = await api.post<Map<String, Object?>>(
      'users',
      body: const {'name': 'Ada'},
      decode: (json) => Map<String, Object?>.from(json! as Map),
    );
    final updated = await api.put<Map<String, Object?>>(
      '/users/7',
      body: const {'name': 'Ada Lovelace'},
      decode: (json) => Map<String, Object?>.from(json! as Map),
    );
    final deleted = await api.delete<Object?>('users/7');

    expect(user, {'id': 7, 'name': 'Ada'});
    expect(created, {'created': true});
    expect(updated, {'updated': true});
    expect(deleted, isNull);
    expect(requests.map((request) => request.method), [
      'GET',
      'POST',
      'PUT',
      'DELETE',
    ]);
    expect(requests.first.url.path, '/v1/users/7');
    expect(requests.first.url.queryParameters, {'active': 'true'});
    expect(requests[1].headers['content-type'], contains('application/json'));
    expect(jsonDecode(requests[1].body), {'name': 'Ada'});
    expect(requests.first.headers['x-client'], 'melvia');
  });

  test('Exposes loading state and reports API error details', () async {
    final responseCompleter = Completer<http.Response>();
    final api = ApiService(
      baseUri: Uri.parse('https://api.example.test/'),
      client: MockClient((_) => responseCompleter.future),
    );
    addTearDown(api.dispose);
    final loadingChanges = <bool>[];
    api.addListener(() => loadingChanges.add(api.isLoading));

    final request = api.get<Object?>('users');
    expect(api.isLoading, isTrue);
    responseCompleter.complete(
      http.Response('{"message":"Access denied"}', 403),
    );

    await expectLater(
      request,
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 403)
            .having((error) => error.message, 'message', 'Access denied'),
      ),
    );

    expect(api.isLoading, isFalse);
    expect(api.lastError?.statusCode, 403);
    expect(loadingChanges, [true, false]);
  });

  test('Rejects malformed success JSON and records the parse error', () async {
    final api = ApiService(
      baseUri: Uri.parse('https://api.example.test/'),
      client: MockClient((_) async => http.Response('not-json', 200)),
    );
    addTearDown(api.dispose);

    await expectLater(
      api.get<Object?>('users'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 200)
            .having(
              (error) => error.message,
              'message',
              'The server returned invalid JSON.',
            ),
      ),
    );
    expect(api.isLoading, isFalse);
    expect(api.lastError?.message, 'The server returned invalid JSON.');
  });
}
