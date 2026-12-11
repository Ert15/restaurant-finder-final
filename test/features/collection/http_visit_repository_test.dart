import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/collection/http_visit_repository.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

import '../../helpers/memory_store.dart';

HttpVisitRepository repoFor(MockClient mock) => HttpVisitRepository(
  ApiClient(mock, host: 'test.example', store: MemoryStore()),
  basePath: '/api/v1',
);

final newVisit = Visit(
  restaurantId: '2',
  restaurantName: 'Сакура',
  address: 'Алматы',
  visitDate: DateTime(2026, 11, 1),
  amount: 8000,
  rating: 4,
  notes: '',
);

void main() {
  test('create sends POST with JSON and accepts 201', () async {
    late http.Request seen;
    final repo = repoFor(
      MockClient((request) async {
        seen = request;
        return http.Response.bytes(
          utf8.encode(jsonEncode({...newVisit.toJson(), 'id': '55'})),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final saved = await repo.create(newVisit);

    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/visits');
    expect(seen.headers['Content-Type'], contains('application/json'));
    expect(saved.id, '55');
  });

  test('delete sends DELETE and accepts 204 with an empty body', () async {
    late http.Request seen;
    final repo = repoFor(
      MockClient((request) async {
        seen = request;
        return http.Response('', 204);
      }),
    );

    await repo.delete('9');

    expect(seen.method, 'DELETE');
    expect(seen.url.path, '/api/v1/visits/9');
  });

  test(
    'a wrong type in the answer becomes BadResponseException with the field',
    () {
      final repo = repoFor(
        MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {...newVisit.toJson(), 'id': '1', 'amount': 'lots'},
              ]),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );

      expect(
        repo.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.message,
            'message',
            contains('amount'),
          ),
        ),
      );
    },
  );
}
