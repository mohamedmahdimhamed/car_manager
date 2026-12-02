import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(SharedPreferences p)
      : _p = p,
        mode = ThemeMode.values.firstWhere(
            (m) => m.name == p.getString('theme'),
            orElse: () => ThemeMode.system);
  final SharedPreferences _p;
  ThemeMode mode;

  String get label => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  IconData get icon => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_outlined,
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
      };

  void cycle() {
    mode = switch (mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    _p.setString('theme', mode.name);
    notifyListeners();
  }
}
