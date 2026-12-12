import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/app.dart';
import 'package:restaurant_finder/features/auth/auth_controller.dart';
import 'package:restaurant_finder/features/auth/fake_auth_repository.dart';
import 'package:restaurant_finder/features/catalogue/fake_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/fake_visit_repository.dart';
import 'package:restaurant_finder/features/map/fake_geocoder.dart';
import 'package:restaurant_finder/features/map/geocoder.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/memory_store.dart';

Future<Widget> buildApp({required bool signedIn}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final store = MemoryStore(signedIn ? 'token' : null);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsController>.value(
        value: SettingsController(prefs),
      ),
      Provider<Geocoder>.value(value: FakeGeocoder()),
      ChangeNotifierProvider<AuthController>(
        create: (_) => AuthController(
          FakeAuthRepository(store),
          store,
          signedIn: signedIn,
        ),
      ),
      ChangeNotifierProvider<SandyqListController>(
        create: (_) => SandyqListController(FakeReasstaransRepository()),
      ),
      ChangeNotifierProvider<CollectionController>(
        create: (_) => CollectionController(FakeVisitRepository()),
      ),
    ],
    child: RestaurantApp(startSignedIn: signedIn),
  );
}

void main() {
  testWidgets('no token: the app opens on the login screen', (tester) async {
    await tester.pumpWidget(await buildApp(signedIn: false));
    await tester.pumpAndSettle();

    expect(find.text('Войти'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('a token: the app opens signed in, with the bottom bar', (
    tester,
  ) async {
    await tester.pumpWidget(await buildApp(signedIn: true));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Войти'), findsNothing);
  });

  testWidgets('a valid login opens the app', (tester) async {
    await tester.pumpWidget(await buildApp(signedIn: false));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'emilys');
    await tester.enterText(fields.at(1), 'emilyspass');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });
}
