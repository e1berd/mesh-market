import 'package:material_ui/material_ui.dart';

const _brandSeed = Color(0xFF00629A);

ColorScheme brandScheme(Brightness brightness) =>
    .fromSeed(seedColor: _brandSeed, brightness: brightness);

ThemeData hoplineTheme(ColorScheme colors) {
  const variant = StyleVariant.material3Expressive;
  return ThemeData(
    colorScheme: colors,
    typography: .material2025(platform: .android),
    scaffoldBackgroundColor: colors.surfaceContainer,
    filledButtonTheme: const FilledButtonThemeData(variant: variant),
    textButtonTheme: const TextButtonThemeData(variant: variant),
    iconButtonTheme: const IconButtonThemeData(variant: variant),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      variant: variant,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.secondaryContainer,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(36)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: .floating,
      shape: StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      border: const OutlineInputBorder(
        borderSide: .none,
        borderRadius: .all(.circular(20)),
      ),
    ),
  );
}

extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
}
