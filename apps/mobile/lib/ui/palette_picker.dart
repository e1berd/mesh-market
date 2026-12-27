import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/palette.dart';
import '../app/settings.dart';
import '../app/theme.dart';
import '../app/wallpaper.dart';
import 'widgets/hue_strip.dart';
import 'widgets/modifiers.dart';
import 'widgets/palette_swatch.dart';
import 'widgets/springs.dart';

const _columns = 3;

class PalettePicker extends ConsumerWidget {
  const PalettePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasWallpaper = context.hasWallpaperColors;
    final choice = ref.watch(paletteProvider).value ?? defaultPalette;
    final selected = choice.palette == .wallpaper && !hasWallpaper
        ? Palette.ocean
        : choice.palette;
    final palettes = [
      for (final palette in Palette.values)
        if (palette != .wallpaper || hasWallpaper) palette,
    ];
    final setting = ref.read(paletteProvider.notifier);
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        for (var start = 0; start < palettes.length; start += _columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: .stretch,
              spacing: 8,
              children: [
                for (var index = start; index < start + _columns; index++)
                  if (index < palettes.length)
                    _PaletteCard(
                      palette: palettes[index],
                      hue: choice.hue,
                      isSelected: palettes[index] == selected,
                      onSelect: () => setting.select(palettes[index]),
                    ).expanded()
                  else
                    const Spacer(),
              ],
            ),
          ),
        if (selected == .custom)
          SpringIn(
            child: HueStrip(hue: choice.hue, onChanged: setting.selectHue),
          ),
      ],
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.hue,
    required this.isSelected,
    required this.onSelect,
  });

  final Palette palette;
  final int hue;
  final bool isSelected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: isSelected ? colors.primaryContainer : colors.surfaceBright,
        clipBehavior: .antiAlias,
        borderRadius: .circular(24),
        child: InkWell(
          onTap: onSelect,
          child: Column(
            spacing: 6,
            children: [
              PaletteSwatch(
                colors: context.schemeOf(palette, colors.brightness, hue),
                isSelected: isSelected,
                backdrop: colors.surfaceBright,
              ),
              Text(
                palette.label,
                textAlign: .center,
                style: context.type.labelLargeEmphasized?.copyWith(
                  color: isSelected
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
              ),
            ],
          ).padding(horizontal: 8, vertical: 14),
        ),
      ),
    );
  }
}
