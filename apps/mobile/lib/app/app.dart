import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/home.dart';
import 'settings.dart';
import 'theme.dart';
import 'wallpaper.dart';

class HoplineApp extends StatelessWidget {
  const HoplineApp({super.key, this.home = const Home()});

  final Widget home;

  @override
  Widget build(BuildContext context) => DynamicColorBuilder(
    builder: (light, dark) => WallpaperColors(
      light: light,
      dark: dark,
      child: ThemedApp(home: home),
    ),
  );
}

class ThemedApp extends ConsumerWidget {
  const ThemedApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:palette, :hue) = ref.watch(paletteProvider).value ?? defaultPalette;
    ThemeData theme(Brightness brightness) =>
        hoplineTheme(context.schemeOf(palette, brightness, hue));
    return MaterialApp(
      title: 'Hopline',
      debugShowCheckedModeBanner: false,
      theme: theme(.light),
      darkTheme: theme(.dark),
      themeMode: ref.watch(themeModeProvider).value ?? .system,
      home: home,
    );
  }
}
