import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'modifiers.dart';
import 'shape_badge.dart';

class MessageState extends StatelessWidget {
  const MessageState({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.action,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      ShapeBadge(
        icon: icon,
        size: 112,
        shape: MaterialShapeBorder(shape: MaterialShapes.softBurst),
        color: context.colors.secondaryContainer,
        onColor: context.colors.onSecondaryContainer,
      ),
      Text(title, textAlign: .center, style: context.type.titleLargeEmphasized),
      Text(
        detail,
        textAlign: .center,
        style: context.type.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      ?action,
    ],
  ).maxWidth(360).padding(horizontal: 24, vertical: 24).centered();
}
