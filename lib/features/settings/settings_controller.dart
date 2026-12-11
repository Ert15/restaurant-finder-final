import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurant_finder/core/state/safe_notifier.dart';

/// Dark mode, start tab, profile photo path.
/// Saved in shared_preferences and READ BEFORE runApp -> no flash of the
/// wrong theme (R20, R32).
class SettingsController extends SafeNotifier {
  SettingsController(SharedPreferences prefs)
    : _prefs = prefs,
      _darkMode = prefs.getBool(_darkKey) ?? false,
      _startTab = prefs.getInt(_tabKey) ?? 0,
      _photoPath = prefs.getString(_photoKey);

  static const String _darkKey = 'dark_mode';
  static const String _tabKey = 'start_tab';
  static const String _photoKey = 'photo_path';

  final SharedPreferences _prefs;

  bool _darkMode;
  int _startTab; // 0 = restaurants, 1 = my visits
  String? _photoPath;

  bool get darkMode => _darkMode;
  int get startTab => _startTab;
  String? get photoPath => _photoPath;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    safeNotify();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setStartTab(int value) async {
    _startTab = value;
    safeNotify();
    await _prefs.setInt(_tabKey, value);
  }

  Future<void> setPhotoPath(String value) async {
    _photoPath = value;
    safeNotify();
    await _prefs.setString(_photoKey, value);
  }
}
