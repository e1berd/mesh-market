import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../../app/theme.dart';
import 'modifiers.dart';
import 'springs.dart';

const _minHeight = 52.0;
const _underline = 4.0;
const _inset = 12.0;

class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.trailing,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Row(
      children: [
        Stack(
          children: [
            Row(
              children: [
                for (final (index, label) in labels.indexed)
                  _tab(context, index, label).expanded(),
              ],
            ),
            Positioned.fill(child: IgnorePointer(child: _line(context))),
          ],
        ).expanded(),
        ?trailing,
      ],
    ),
  );

  Widget _tab(BuildContext context, int index, String label) => Semantics(
    button: true,
    selected: index == selected,
    inMutuallyExclusiveGroup: true,
    child: InkWell(
      onTap: () => onSelect(index),
      borderRadius: const .vertical(top: .circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Text(
          label,
          maxLines: 1,
          overflow: .ellipsis,
          style: context.type.titleMediumEmphasized?.copyWith(
            color: index == selected
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
          ),
        ).centered(),
      ),
    ),
  );

  Widget _line(BuildContext context) {
    final isMovingRight = selected > 0;
    final (leading, trailing) = (context.spatialSpring, context.slowSpring);
    return SingleMotionBuilder(
      value: selected.toDouble(),
      motion: isMovingRight ? trailing : leading,
      builder: (_, left, _) => SingleMotionBuilder(
        value: selected + 1,
        motion: isMovingRight ? leading : trailing,
        builder: (_, right, _) => CustomPaint(
          painter: _UnderlinePainter(
            left: left / labels.length,
            right: right / labels.length,
            color: context.colors.primary,
          ),
        ),
      ),
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.left,
    required this.right,
    required this.color,
  });

  final double left;
  final double right;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const corner = Radius.circular(_underline);
    canvas.drawRRect(
      .fromLTRBAndCorners(
        size.width * left + _inset,
        size.height - _underline,
        size.width * right - _inset,
        size.height,
        topLeft: corner,
        topRight: corner,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      left != old.left || right != old.right || color != old.color;
}
