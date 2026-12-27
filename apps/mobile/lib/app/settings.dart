import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palette.dart';

final themeModeProvider = AsyncNotifierProvider<ThemeModeSetting, ThemeMode>(
  ThemeModeSetting.new,
);

class ThemeModeSetting extends AsyncNotifier<ThemeMode> {
  static const _key = 'theme_mode';
  late final _preferences = SharedPreferencesAsync();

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

typedef PaletteChoice = ({Palette palette, int hue});

const PaletteChoice defaultPalette = (palette: .wallpaper, hue: defaultHue);

final paletteProvider = AsyncNotifierProvider<PaletteSetting, PaletteChoice>(
  PaletteSetting.new,
);

class PaletteSetting extends AsyncNotifier<PaletteChoice> {
  static const _paletteKey = 'palette';
  static const _hueKey = 'palette_hue';
  late final _preferences = SharedPreferencesAsync();

  @override
  Future<PaletteChoice> build() async {
    final palette = await _preferences.getString(_paletteKey);
    final hue = await _preferences.getInt(_hueKey);
    return (
      palette: Palette.values.asNameMap()[palette] ?? defaultPalette.palette,
      hue: hue ?? defaultPalette.hue,
    );
  }

  Future<void> select(Palette palette) async {
    final hue = state.value?.hue ?? defaultHue;
    state = AsyncData((palette: palette, hue: hue));
    await _preferences.setString(_paletteKey, palette.name);
  }

  Future<void> selectHue(int hue) async {
    state = AsyncData((palette: .custom, hue: hue));
    await _preferences.setString(_paletteKey, Palette.custom.name);
    await _preferences.setInt(_hueKey, hue);
  }
}
