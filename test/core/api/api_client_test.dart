import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';

import '../../helpers/memory_store.dart';

ApiClient clientFor(MockClient mock, {String? token, Duration? timeout}) =>
    ApiClient(
      mock,
      host: 'test.example',
      store: MemoryStore(token),
      timeout: timeout ?? const Duration(seconds: 10),
    );

void main() {
  test('404 becomes NotFoundException', () {
    final api = clientFor(MockClient((_) async => http.Response('', 404)));
    expect(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final api = clientFor(MockClient((_) async => http.Response('', 500)));
    expect(
      api.get('/x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException becomes NoConnectionException', () {
    final api = clientFor(
      MockClient((_) async => throw const SocketException('offline')),
    );
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('TLS hostname mismatch becomes a specific certificate exception', () {
    final api = clientFor(
      MockClient((_) async => throw HandshakeException('hostname mismatch')),
    );
    expect(api.get('/x'), throwsA(isA<TlsHandshakeException>()));
  });

  test(
    'a server that never answers becomes NoConnectionException (timeout)',
    () {
      final never = Completer<http.Response>(); // never completed
      final api = clientFor(
        MockClient((_) => never.future),
        timeout: const Duration(milliseconds: 50),
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    },
  );

  test('401 becomes UnauthorizedException', () {
    final api = clientFor(MockClient((_) async => http.Response('', 401)));
    expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
  });

  test('broken JSON becomes BadResponseException', () {
    final api = clientFor(
      MockClient((_) async => http.Response('<html>', 200)),
    );
    expect(api.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('the token from storage is added as a Bearer header', () async {
    String? seen;
    final api = clientFor(
      MockClient((request) async {
        seen = request.headers['Authorization'];
        return http.Response('[]', 200);
      }),
      token: 'abc',
    );
    await api.get('/x');
    expect(seen, 'Bearer abc');
  });

  test('401 calls onUnauthorized when the API gets our token (F3)', () async {
    var called = 0;
    final store = MemoryStore('t');
    final api = ApiClient(
      MockClient((_) async => http.Response('', 401)),
      host: 'test.example',
      store: store,
      onUnauthorized: () async {
        called++;
        await store.deleteToken();
      },
    );
    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(called, 1);
    expect(store.token, isNull);
  });

  test('401 from a public API (no token) does NOT log the user out', () async {
    var called = 0;
    final api = ApiClient(
      MockClient((_) async => http.Response('', 401)),
      host: 'test.example',
      store: MemoryStore('t'),
      sendToken: false,
      onUnauthorized: () async {
        called++;
      },
    );
    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(called, 0);
  });
}
