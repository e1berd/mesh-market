import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../../app/theme.dart';
import 'modifiers.dart';
import 'springs.dart';

const _innerRadius = 8.0;
const _emphasizedShare = 0.12;

class GroupButton {
  const GroupButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isFilled = false,
    this.isSelected,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isFilled;
  final bool? isSelected;
}

class ButtonGroup extends StatefulWidget {
  const ButtonGroup({super.key, required this.buttons, this.height = 48});

  final List<GroupButton> buttons;
  final double height;

  @override
  State<ButtonGroup> createState() => _ButtonGroupState();
}

class _ButtonGroupState extends State<ButtonGroup> {
  int? _pressed;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: .stretch,
      spacing: 3,
      children: [
        for (final (index, button) in widget.buttons.indexed)
          _Segment(
            button: button,
            minHeight: widget.height,
            isFirst: index == 0,
            isLast: index == widget.buttons.length - 1,
            isPressed: index == _pressed,
            onPressChanged: (isPressed) =>
                setState(() => _pressed = isPressed ? index : null),
          ),
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.button,
    required this.minHeight,
    required this.isFirst,
    required this.isLast,
    required this.isPressed,
    required this.onPressChanged,
  });

  final GroupButton button;
  final double minHeight;
  final bool isFirst;
  final bool isLast;
  final bool isPressed;
  final ValueChanged<bool> onPressChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = button.isSelected ?? false;
    final (background, foreground) = switch (button) {
      _ when button.isFilled || isSelected => (
        colors.primary,
        colors.onPrimary,
      ),
      GroupButton(isSelected: false) => (
        colors.surfaceContainerHighest,
        colors.onSurface,
      ),
      _ => (colors.secondaryContainer, colors.onSecondaryContainer),
    };
    return SingleMotionBuilder(
      value: isPressed || isSelected ? 1 : 0,
      motion: context.fastSpring,
      builder: (_, emphasis, child) => Expanded(
        flex: (1000 * (1 + _emphasizedShare * emphasis)).round(),
        child: TweenAnimationBuilder(
          tween: ColorTween(end: background),
          duration: const Duration(milliseconds: 150),
          builder: (_, color, child) => Material(
            color: color,
            clipBehavior: .antiAlias,
            borderRadius: .horizontal(
              left: _corner(isFirst, emphasis),
              right: _corner(isLast, emphasis),
            ),
            child: child,
          ),
          child: child,
        ),
      ),
      child: Semantics(
        button: true,
        selected: button.isSelected,
        child: InkWell(
          onTap: button.onPressed,
          onHighlightChanged: onPressChanged,
          child: _content(context, foreground),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Color foreground) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Row(
      mainAxisAlignment: .center,
      spacing: 8,
      children: [
        if (button.icon case final icon?)
          Icon(icon, size: 20, color: foreground),
        Flexible(
          child: Text(
            button.label,
            maxLines: 1,
            overflow: .ellipsis,
            style: context.type.labelLargeEmphasized?.copyWith(
              color: foreground,
            ),
          ),
        ),
      ],
    ).padding(horizontal: 12, vertical: 8),
  );

  Radius _corner(bool isOuter, double emphasis) {
    final full = minHeight / 2;
    if (isOuter) return .circular(full);
    final radius = _innerRadius + (full - _innerRadius) * emphasis;
    return .circular(radius.clamp(0, full));
  }
}
