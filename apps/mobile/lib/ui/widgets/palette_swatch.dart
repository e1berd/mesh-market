import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import 'springs.dart';

const _side = 48.0;
const _backdrop = 60.0;

class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({
    super.key,
    required this.colors,
    required this.isSelected,
    required this.backdrop,
  });

  final ColorScheme colors;
  final bool isSelected;
  final Color backdrop;

  @override
  Widget build(BuildContext context) => SingleMotionBuilder(
    value: isSelected ? 1 : 0,
    motion: context.spatialSpring,
    builder: (_, selected, child) => DecoratedBox(
      decoration: BoxDecoration(
        shape: .circle,
        color: backdrop.withValues(alpha: selected.clamp(0, 1)),
      ),
      child: Transform.rotate(angle: selected * pi / 4, child: child),
    ),
    child: SizedBox.square(
      dimension: _backdrop,
      child: Center(
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: MaterialShapeBorder(shape: MaterialShapes.sunny),
          ),
          child: SizedBox.square(
            dimension: _side,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Expanded(child: ColoredBox(color: colors.primary)),
                Expanded(
                  child: Row(
                    crossAxisAlignment: .stretch,
                    children: [
                      Expanded(
                        child: ColoredBox(color: colors.primaryContainer),
                      ),
                      Expanded(child: ColoredBox(color: colors.tertiary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
