import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/catalogue/fake_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';
import 'package:restaurant_finder/features/catalogue/tape.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/fake_visit_repository.dart';

void main() {
  testWidgets('restaurant grid remains usable with large system text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = SandyqListController(FakeReasstaransRepository());
    await controller.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SandyqListController>.value(value: controller),
          ChangeNotifierProvider<CollectionController>(
            create: (_) => CollectionController(FakeVisitRepository()),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: const Tape(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Бешбармак Хаус'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error state shows a message and "Повторить" reloads', (
    tester,
  ) async {
    final repo = FakeReasstaransRepository()
      ..failWith = const ServerException(503);
    final controller = SandyqListController(repo);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SandyqListController>.value(value: controller),
          ChangeNotifierProvider<CollectionController>(
            create: (_) => CollectionController(FakeVisitRepository()),
          ),
        ],
        child: const MaterialApp(home: Tape()),
      ),
    );
    await controller.load();
    await tester.pump();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);

    repo.failWith = null; // the server is back
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Повторить'), findsNothing);
    expect(find.text('Бешбармак Хаус'), findsOneWidget);
  });
}
