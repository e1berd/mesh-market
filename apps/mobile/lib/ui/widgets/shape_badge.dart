import 'package:material_ui/material_ui.dart';

import 'modifiers.dart';

class ShapeBadge extends StatelessWidget {
  const ShapeBadge({
    super.key,
    required this.icon,
    required this.shape,
    required this.color,
    required this.onColor,
    this.size = 56,
  });

  final IconData icon;
  final ShapeBorder shape;
  final Color color;
  final Color onColor;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    color: onColor,
    size: size * 0.45,
  ).centered().frame(width: size, height: size).background(color, shape: shape);
}
