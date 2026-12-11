import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/collection_screen.dart';
import 'package:restaurant_finder/features/collection/fake_visit_repository.dart';

void main() {
  testWidgets('visits use a list below 600 px and a grid at 600 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(599, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = CollectionController(FakeVisitRepository());
    await controller.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionController>.value(
        value: controller,
        child: MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: const CollectionScreen(),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(600, 800);
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error state shows Retry, then the visits appear', (
    tester,
  ) async {
    final repo = FakeVisitRepository()
      ..failWith = const NoConnectionException();
    final controller = CollectionController(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionController>.value(
        value: controller,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    await controller.load();
    await tester.pump();

    expect(find.text('Повторить'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Бешбармак Хаус'), findsOneWidget);
  });

  testWidgets('empty state shows a sentence and an action', (tester) async {
    final controller = CollectionController(
      FakeVisitRepository(seed: const []),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionController>.value(
        value: controller,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    await controller.load();
    await tester.pump();

    expect(find.text('Пока нет визитов.'), findsOneWidget);
    expect(find.text('Добавить визит'), findsOneWidget);
  });

  testWidgets('failed reload keeps the visits and shows the last error', (
    tester,
  ) async {
    final repo = FakeVisitRepository();
    final controller = CollectionController(repo);
    await controller.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionController>.value(
        value: controller,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );

    repo.failWith = const NoConnectionException();
    await controller.load();
    await tester.pump();

    expect(find.text('Бешбармак Хаус'), findsOneWidget);
    expect(find.textContaining('Нет интернета'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Нет интернета'), findsNothing);
    expect(find.text('Бешбармак Хаус'), findsOneWidget);
  });
}
