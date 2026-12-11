import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/app.dart';
import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/env.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/core/storage/secure_store.dart';
import 'package:restaurant_finder/features/auth/auth_controller.dart';
import 'package:restaurant_finder/features/auth/auth_repository.dart';
import 'package:restaurant_finder/features/auth/fake_auth_repository.dart';
import 'package:restaurant_finder/features/auth/http_auth_repository.dart';
import 'package:restaurant_finder/features/catalogue/fake_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/http_reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_repository.dart';
import 'package:restaurant_finder/features/catalogue/sandyq_list_controller.dart';
import 'package:restaurant_finder/features/collection/collection_controller.dart';
import 'package:restaurant_finder/features/collection/fake_visit_repository.dart';
import 'package:restaurant_finder/features/collection/http_visit_repository.dart';
import 'package:restaurant_finder/features/collection/visit_repository.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _returnToLogin(NavigatorState navigator) async {
  await navigator.pushNamedAndRemoveUntil<void>(Routes.login, (_) => false);
}

/// The COMPOSITION ROOT (R19): the only place that decides
/// "real network" or "fakes" and names the Http... classes.
/// (Firebase.initializeApp is gone.)
///
///   flutter run                                  -> real network
///   flutter run --dart-define=USE_FAKES=true     -> no network at all
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read everything we need BEFORE runApp -> no flash of wrong theme / screen.
  final prefs = await SharedPreferences.getInstance();
  final store = SecureStore();
  final signedIn = await store.hasToken();
  final settings = SettingsController(prefs);

  final AuthRepository auth;
  final ReasstaransRepository restaurants;
  final VisitRepository visits;

  if (Env.useFakes || kIsWeb) {
    const pause = Duration(milliseconds: 400);
    auth = FakeAuthRepository(store, delay: pause);
    restaurants = FakeReasstaransRepository(delay: pause);
    visits = FakeVisitRepository(delay: pause);
  } else {
    auth = HttpAuthRepository(
      ApiClient.real(host: 'dummyjson.com', store: store, sendToken: false),
      store,
    );
    restaurants = HttpReasstaransRepository(
      ApiClient.real(host: Env.catalogueHost, store: store, sendToken: false),
      getApplicationDocumentsDirectory,
      path: Env.cataloguePath,
    );
    visits = HttpVisitRepository(
      ApiClient.real(
        host: Env.host,
        store: store,
        // F3: a 401 clears the token and sends the user to the login screen.
        onUnauthorized: () async {
          await store.deleteToken();
          final navigator = appNavigatorKey.currentState;
          if (navigator != null) {
            unawaited(_returnToLogin(navigator));
          }
        },
      ),
      basePath: Env.basePath,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsController>.value(value: settings),
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(auth, store, signedIn: signedIn),
        ),
        ChangeNotifierProvider<SandyqListController>(
          create: (_) {
            final controller = SandyqListController(restaurants);
            unawaited(controller.load());
            return controller;
          },
        ),
        ChangeNotifierProvider<CollectionController>(
          create: (_) {
            final controller = CollectionController(visits);
            unawaited(controller.load());
            return controller;
          },
        ),
      ],
      child: RestaurantApp(startSignedIn: signedIn),
    ),
  );
}
