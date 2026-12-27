part of 'm3e_options_menu.dart';

class _OptionsMenuLayout extends SingleChildLayoutDelegate {
  const _OptionsMenuLayout({
    required this.anchorRect,
    required this.visibleRect,
    required this.textDirection,
  });

  final Rect anchorRect;
  final Rect visibleRect;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.loose(
      Size(math.max(0, visibleRect.width), math.max(0, visibleRect.height)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const gap = 6.0;
    final minX = visibleRect.left;
    final maxX = math.max(minX, visibleRect.right - childSize.width);
    final desiredX = textDirection == TextDirection.ltr
        ? anchorRect.right - childSize.width
        : anchorRect.left;
    final x = desiredX.clamp(minX, maxX);

    final below = anchorRect.bottom + gap;
    final above = anchorRect.top - gap - childSize.height;
    final spaceBelow = visibleRect.bottom - anchorRect.bottom - gap;
    final spaceAbove = anchorRect.top - visibleRect.top - gap;
    final preferredY = childSize.height <= spaceBelow
        ? below
        : childSize.height <= spaceAbove
        ? above
        : spaceBelow >= spaceAbove
        ? below
        : above;
    final minY = visibleRect.top;
    final maxY = math.max(minY, visibleRect.bottom - childSize.height);
    final y = preferredY.clamp(minY, maxY);

    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_OptionsMenuLayout oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        visibleRect != oldDelegate.visibleRect ||
        textDirection != oldDelegate.textDirection;
  }
}
