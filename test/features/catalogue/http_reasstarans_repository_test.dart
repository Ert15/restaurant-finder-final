import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/catalogue/http_reasstarans_repository.dart';

import '../../helpers/memory_store.dart';

final _body = jsonEncode({
  'data': [
    {
      'id': 1,
      'name': 'Сакура',
      'description': 'Суши',
      'address': 'Алматы',
      'images': [
        {'path': 'https://example.com/a.jpg'},
      ],
    },
  ],
});

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('rf_cache'));
  tearDown(() => dir.deleteSync(recursive: true));

  HttpReasstaransRepository repoFor(MockClient mock) =>
      HttpReasstaransRepository(
        ApiClient(mock, host: 'test.example', store: MemoryStore()),
        () async => dir,
        path: '/api/items',
      );

  test('reads the "data" list and sends the search text to the API', () async {
    late http.Request seen;
    final repo = repoFor(
      MockClient((request) async {
        seen = request;
        return http.Response.bytes(
          utf8.encode(_body),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final page = await repo.fetchReasstarans(query: 'сак');

    expect(
      seen.url.queryParameters[HttpReasstaransRepository.searchParam],
      'сак',
    );
    expect(page.items.single.name, 'Сакура');
    expect(page.fromCache, isFalse);
  });

  test('offline: the saved copy is returned and marked as old', () async {
    // 1st call works and writes the cache file
    await repoFor(
      MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(_body),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    ).fetchReasstarans();
    // 2nd call has no network
    final offline = repoFor(
      MockClient((_) async => throw const SocketException('x')),
    );
    final page = await offline.fetchReasstarans();
    expect(page.fromCache, isTrue);
    expect(page.items.single.id, '1');
  });

  test('offline with no cache is an honest error', () {
    final repo = repoFor(
      MockClient((_) async => throw const SocketException('x')),
    );
    expect(repo.fetchReasstarans(), throwsA(isA<NoConnectionException>()));
  });

  test('an answer without "data" is a BadResponseException', () {
    final repo = repoFor(
      MockClient((_) async => http.Response('{"x":1}', 200)),
    );
    expect(repo.fetchReasstarans(), throwsA(isA<BadResponseException>()));
  });
}
