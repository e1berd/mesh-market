import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/home.dart';
import 'settings.dart';
import 'theme.dart';

class HoplineApp extends ConsumerWidget {
  const HoplineApp({super.key, this.home = const Home()});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DynamicColorBuilder(
      builder: (light, dark) => MaterialApp(
        title: 'Hopline',
        debugShowCheckedModeBanner: false,
        theme: hoplineTheme(light ?? brandScheme(.light)),
        darkTheme: hoplineTheme(dark ?? brandScheme(.dark)),
        themeMode: ref.watch(themeModeProvider).value ?? .system,
        home: home,
      ),
    );
  }
}
