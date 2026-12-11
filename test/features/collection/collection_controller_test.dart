import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/fake_visit_repository.dart';
import 'package:restaurant_finder/features/collection/visit.dart';

void main() {
  test('load puts the visits into items', () async {
    final controller = CollectionController(FakeVisitRepository());
    await controller.load();
    expect(controller.items.length, 2);
  });

  test('NoConnectionException is stored as error', () async {
    final repo = FakeVisitRepository()
      ..failWith = const NoConnectionException();
    final controller = CollectionController(repo);
    await controller.load();
    expect(controller.error, isA<NoConnectionException>());
  });

  test('delete removes the item only after the server said OK', () async {
    final repo = FakeVisitRepository();
    final controller = CollectionController(repo);
    await controller.load();

    repo.failWith = const ServerException(500);
    await expectLater(controller.delete('1'), throwsA(isA<ServerException>()));
    expect(controller.items.length, 2); // still there

    repo.failWith = null;
    await controller.delete('1');
    expect(controller.items.length, 1);
  });

  test('save of a new visit adds the item the server returned', () async {
    final controller = CollectionController(FakeVisitRepository());
    await controller.load();

    final draft = Visit(
      restaurantId: '3',
      restaurantName: 'Траттория',
      address: 'Алматы',
      visitDate: DateTime(2026, 11, 20),
      amount: 9000,
      rating: 5,
      notes: '',
    );
    final saved = await controller.save(draft);

    expect(saved.id, isNotNull); // the fake server gave it an id
    expect(controller.items.length, 3);
  });
}
