import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/catalogue/fake_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';

void main() {
  test('load puts the restaurants into items', () async {
    final c = SandyqListController(FakeReasstaransRepository());
    await c.load();
    expect(c.items, isNotEmpty);
    expect(c.error, isNull);
    expect(c.loading, isFalse);
  });

  test('NoConnectionException is stored as error', () async {
    final repo = FakeReasstaransRepository()
      ..failWith = const NoConnectionException();
    final c = SandyqListController(repo);
    await c.load();
    expect(c.error, isA<NoConnectionException>());
  });

  test('search goes to the repository only for 3+ letters', () async {
    final c = SandyqListController(FakeReasstaransRepository());
    await c.search('сак');
    expect(c.items.length, 1);
    expect(c.items.first.name, 'Сакура');
    await c.search('са'); // too short -> everything again
    expect(c.items.length, FakeReasstaransRepository.data.length);
  });

  test('a saved copy sets the stale flag', () async {
    final repo = FakeReasstaransRepository()..pretendOffline = true;
    final c = SandyqListController(repo);
    await c.load();
    expect(c.fromCache, isTrue);
    expect(c.savedAt, isNotNull);
  });
}
