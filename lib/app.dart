import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/core/routes.dart';
import 'package:restaurant_finder/features/auth/login_screen.dart';
import 'package:restaurant_finder/features/catalogue/detal.dart';
import 'package:restaurant_finder/features/catalogue/reasstarans_list.dart';
import 'package:restaurant_finder/features/collection/visit.dart';
import 'package:restaurant_finder/features/collection/visit_form_args.dart';
import 'package:restaurant_finder/features/collection/visit_form_screen.dart';
import 'package:restaurant_finder/features/home/botton.dart';
import 'package:restaurant_finder/features/settings/about_screen.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';

/// Lets code outside the widget tree (the 401 handler) change screens.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Replaces the old Firebase auth stream:
/// signed in or not is decided ONCE in main() from the stored token (R28).
class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key, required this.startSignedIn});

  final bool startSignedIn;

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case Routes.detal:
        final restaurant = settings.arguments;
        if (restaurant is! ReasstaransList) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Detal(restaurant: restaurant),
        );
      case Routes.visitForm:
        final args = settings.arguments;
        // The form returns the saved Visit through pop.
        return MaterialPageRoute<Visit>(
          settings: settings,
          builder: (_) => VisitFormScreen(
            args: args is VisitFormArgs ? args : const VisitFormArgs(),
          ),
        );
      case Routes.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
      case Routes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const Botton(),
        );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsController, bool>((s) => s.darkMode);
    const red = Color.fromRGBO(210, 49, 49, 1); // your original red

    return MaterialApp(
      title: 'Restaurant Finder',
      navigatorKey: appNavigatorKey,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: red, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: red,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      initialRoute: startSignedIn ? Routes.home : Routes.login,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
