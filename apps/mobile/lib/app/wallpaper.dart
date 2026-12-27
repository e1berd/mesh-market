import 'package:material_ui/material_ui.dart';

import 'palette.dart';

class WallpaperColors extends InheritedWidget {
  const WallpaperColors({
    super.key,
    required this.light,
    required this.dark,
    required super.child,
  });

  final ColorScheme? light;
  final ColorScheme? dark;

  static WallpaperColors? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType();

  ColorScheme? of(Brightness brightness) => brightness == .dark ? dark : light;

  @override
  bool updateShouldNotify(WallpaperColors old) =>
      light != old.light || dark != old.dark;
}

extension PaletteColors on BuildContext {
  bool get hasWallpaperColors => WallpaperColors.maybeOf(this)?.light != null;

  ColorScheme schemeOf(Palette palette, Brightness brightness, int hue) {
    final wallpaper = palette == .wallpaper
        ? WallpaperColors.maybeOf(this)?.of(brightness)
        : null;
    return wallpaper ?? palette.scheme(brightness, hue: hue);
  }
}
