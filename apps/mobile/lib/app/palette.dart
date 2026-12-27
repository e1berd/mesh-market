import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

const hueStep = 15;
const defaultHue = 210;
const _neutralChromaLimit = 12;
const _brandSeed = Color(0xFF00629A);
final _error = TonalPalette.of(25, 84);

typedef _Hue = (double hue, double chroma);

enum Palette {
  wallpaper('Как обои'),
  ocean('Океан'),
  indigo('Индиго', (272, 56), (345, 48)),
  violet('Фиалка', (296, 54), (165, 38)),
  rose('Роза', (2, 60), (292, 46)),
  coral('Коралл', (36, 62), (200, 34)),
  amber('Янтарь', (76, 52), (155, 38)),
  emerald('Изумруд', (150, 44), (232, 44)),
  teal('Бирюза', (195, 38), (300, 44)),
  graphite('Графит', (245, 8), (255, 50)),
  custom('Свой цвет');

  const Palette(this.label, [this._primary, this._tertiary]);

  final String label;
  final _Hue? _primary;
  final _Hue? _tertiary;

  ColorScheme scheme(Brightness brightness, {int hue = defaultHue}) =>
      switch ((this, _primary, _tertiary)) {
        (.custom, _, _) => _schemeOf(
          (hue.toDouble(), 52),
          (_accentHue(hue).toDouble(), 44),
          brightness,
        ),
        (_, final primary?, final tertiary?) => _schemeOf(
          primary,
          tertiary,
          brightness,
        ),
        _ => .fromSeed(seedColor: _brandSeed, brightness: brightness),
      };
}

Color hueColor(int hue, Brightness brightness) =>
    Color(Hct.from(hue.toDouble(), 52, brightness == .dark ? 75 : 55).toInt());

int _accentHue(int hue) {
  final shifted = (hue + 60) % 360;
  final isMuddy = shifted >= 5 && shifted <= 115;
  return isMuddy ? (hue + 270) % 360 : shifted;
}

ColorScheme _schemeOf(_Hue primary, _Hue tertiary, Brightness brightness) {
  final (hue, chroma) = primary;
  final isNeutral = chroma < _neutralChromaLimit;
  TonalPalette tinted(double usual, double neutral) =>
      .of(hue, isNeutral ? neutral : usual);
  Color Function(int light, int dark) from(TonalPalette palette) =>
      (light, dark) => Color(palette.get(brightness == .dark ? dark : light));

  final main = from(.of(hue, chroma));
  final accent = from(.of(tertiary.$1, tertiary.$2));
  final second = from(tinted(18, 5));
  final neutral = from(tinted(6, 2));
  final variant = from(tinted(9, 4));
  final error = from(_error);
  return ColorScheme(
    brightness: brightness,
    primary: main(40, 80),
    onPrimary: main(100, 20),
    primaryContainer: main(88, 32),
    onPrimaryContainer: main(10, 92),
    primaryFixed: main(90, 90),
    primaryFixedDim: main(80, 80),
    onPrimaryFixed: main(10, 10),
    onPrimaryFixedVariant: main(30, 30),
    secondary: second(40, 80),
    onSecondary: second(100, 20),
    secondaryContainer: second(89, 28),
    onSecondaryContainer: second(12, 90),
    secondaryFixed: second(90, 90),
    secondaryFixedDim: second(80, 80),
    onSecondaryFixed: second(10, 10),
    onSecondaryFixedVariant: second(30, 30),
    tertiary: accent(42, 80),
    onTertiary: accent(100, 20),
    tertiaryContainer: accent(89, 32),
    onTertiaryContainer: accent(12, 92),
    tertiaryFixed: accent(90, 90),
    tertiaryFixedDim: accent(80, 80),
    onTertiaryFixed: accent(10, 10),
    onTertiaryFixedVariant: accent(30, 30),
    error: error(40, 80),
    onError: error(100, 20),
    errorContainer: error(90, 30),
    onErrorContainer: error(10, 90),
    surface: neutral(98, 6),
    onSurface: neutral(10, 92),
    surfaceDim: neutral(87, 6),
    surfaceBright: neutral(98, 24),
    surfaceContainerLowest: neutral(100, 4),
    surfaceContainerLow: neutral(96, 10),
    surfaceContainer: neutral(94, 12),
    surfaceContainerHigh: neutral(92, 17),
    surfaceContainerHighest: neutral(90, 22),
    onSurfaceVariant: variant(32, 78),
    outline: variant(50, 60),
    outlineVariant: variant(80, 30),
    inverseSurface: neutral(20, 90),
    onInverseSurface: neutral(95, 20),
    inversePrimary: main(80, 40),
    surfaceTint: main(40, 80),
  );
}
