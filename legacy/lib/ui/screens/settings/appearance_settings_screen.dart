import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../../i18n/strings.g.dart';
import '../../../state/app_providers.dart';
import '../../widgets/expressive.dart';
import 'settings_page_scaffold.dart';
import 'widgets/palette_picker.dart';

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final colors = context.colors;
    final t = context.t.settings;

    return SettingsPageScaffold(
      title: t.appearance,
      embedded: embedded,
      children: [
        ExpressiveSection(
          title: t.appearance,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, c) {
                      final w = _segmentWidth(c.maxWidth, 3);
                      final labels = [t.themeSystem, t.themeLight, t.themeDark];
                      final showLabels = labels.every(
                        (label) => _themeLabelFits(context, label, w),
                      );
                      return M3EToggleButtonGroup(
                        actions: [
                          M3EToggleButtonGroupAction(
                            icon: const Icon(Icons.brightness_auto_rounded),
                            label: showLabels ? Text(t.themeSystem) : null,
                            semanticLabel: t.themeSystem,
                            tooltip: t.themeSystem,
                            width: w,
                          ),
                          M3EToggleButtonGroupAction(
                            icon: const Icon(Icons.light_mode_rounded),
                            label: showLabels ? Text(t.themeLight) : null,
                            semanticLabel: t.themeLight,
                            tooltip: t.themeLight,
                            width: w,
                          ),
                          M3EToggleButtonGroupAction(
                            icon: const Icon(Icons.dark_mode_rounded),
                            label: showLabels ? Text(t.themeDark) : null,
                            semanticLabel: t.themeDark,
                            tooltip: t.themeDark,
                            width: w,
                          ),
                        ],
                        type: .connected,
                        size: .sm,
                        style: .tonal,
                        overflow: M3EButtonGroupOverflow.none,
                        selectedIndex: config.themeMode.index,
                        onSelectedIndexChanged: (i) {
                          if (i != null) {
                            notifier.setThemeMode(ThemeMode.values[i]);
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ExpressiveSwitcher(
                    child: Text(
                      key: ValueKey(config.themeMode),
                      switch (config.themeMode) {
                        ThemeMode.system => t.themeSystemHint,
                        ThemeMode.light => t.themeLightHint,
                        ThemeMode.dark => t.themeDarkHint,
                      },
                    ).size(12.5).color(colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            PalettePicker(
              selectedId: config.themeSchemeId,
              onSelected: notifier.setThemeScheme,
            ),
          ],
        ),
        ExpressiveSection(
          title: t.languageTitle,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Text(
                    t.languageSubtitle,
                  ).size(14).color(colors.onSurface).padding(bottom: 12),
                  LayoutBuilder(
                    builder: (context, c) {
                      final w = _segmentWidth(c.maxWidth, 2);
                      return M3EToggleButtonGroup(
                        actions: [
                          M3EToggleButtonGroupAction(
                            label: Text(t.languageEnglish),
                            width: w,
                          ),
                          M3EToggleButtonGroupAction(
                            label: Text(t.languageRussian),
                            width: w,
                          ),
                        ],
                        type: .connected,
                        size: .sm,
                        style: .tonal,
                        overflow: M3EButtonGroupOverflow.none,
                        selectedIndex:
                            LocaleSettings.currentLocale == AppLocale.en
                            ? 0
                            : 1,
                        onSelectedIndexChanged: (i) {
                          if (i != null) {
                            notifier.setLocale(
                              i == 0 ? AppLocale.en : AppLocale.ru,
                            );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

double _segmentWidth(double maxWidth, int count) {
  const connectedGap = 2.0;
  const focusRingSlack = 4.0;
  final usable = maxWidth - (count - 1) * connectedGap - focusRingSlack;
  return usable / count;
}

bool _themeLabelFits(BuildContext context, String label, double width) {
  final painter = TextPainter(
    text: TextSpan(style: context.textTheme.labelLarge, text: label),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  return painter.width + 64 <= width;
}
