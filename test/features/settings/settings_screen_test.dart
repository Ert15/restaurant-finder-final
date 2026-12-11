import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_finder/features/settings/settings_controller.dart';
import 'package:restaurant_finder/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings screen exposes theme, About, and sign-out actions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsController(prefs);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>.value(
        value: settings,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );

    expect(find.text('Профиль'), findsOneWidget);
    expect(find.text('Тёмная тема'), findsOneWidget);
    expect(find.text('О приложении'), findsOneWidget);
    expect(find.text('ВЫЙТИ'), findsOneWidget);
  });
}
