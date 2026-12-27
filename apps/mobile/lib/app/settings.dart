import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeModeProvider = AsyncNotifierProvider<ThemeModeSetting, ThemeMode>(
  ThemeModeSetting.new,
);

class ThemeModeSetting extends AsyncNotifier<ThemeMode> {
  static const _key = 'theme_mode';
  final _preferences = SharedPreferencesAsync();

  @override
  Future<ThemeMode> build() async {
    final saved = await _preferences.getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? .system;
  }

  Future<void> select(ThemeMode mode) async {
    state = AsyncData(mode);
    await _preferences.setString(_key, mode.name);
  }
}
