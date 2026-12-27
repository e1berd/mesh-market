import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../../app/theme.dart';
import 'modifiers.dart';
import 'springs.dart';

const _outerRadius = 28.0;
const _innerRadius = 6.0;
const _pressedRadius = 36.0;

class TileGroup extends StatelessWidget {
  const TileGroup({super.key, this.title, required this.tiles});

  final String? title;
  final List<Tile> tiles;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 3,
    children: [
      if (title case final title?)
        Semantics(
          container: true,
          header: true,
          child: Text(
            title,
            style: context.type.titleSmallEmphasized?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ).padding(horizontal: 16, bottom: 8),
      for (final (index, tile) in tiles.indexed)
        _TileSurface(
          key: tile.key,
          tile: tile,
          isFirst: index == 0,
          isLast: index == tiles.length - 1,
        ),
    ],
  );
}

class Tile {
  const Tile({
    this.key,
    required this.leading,
    required this.title,
    required this.detail,
    this.trailing,
    this.footer,
    this.onTap,
  });

  final Key? key;
  final Widget leading;
  final String title;
  final String detail;
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onTap;
}

class _TileSurface extends StatefulWidget {
  const _TileSurface({
    super.key,
    required this.tile,
    required this.isFirst,
    required this.isLast,
  });

  final Tile tile;
  final bool isFirst;
  final bool isLast;

  @override
  State<_TileSurface> createState() => _TileSurfaceState();
}

class _TileSurfaceState extends State<_TileSurface> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final tile = widget.tile;
    return Semantics(
      container: true,
      child: SingleMotionBuilder(
        value: _isPressed ? 1 : 0,
        motion: context.fastSpring,
        builder: (_, pressed, child) => Material(
          color: context.colors.surfaceBright,
          clipBehavior: .antiAlias,
          borderRadius: .vertical(
            top: _corner(widget.isFirst, pressed),
            bottom: _corner(widget.isLast, pressed),
          ),
          child: child,
        ),
        child: InkWell(
          onTap: tile.onTap,
          onHighlightChanged: (isPressed) =>
              setState(() => _isPressed = isPressed),
          child: Column(
            spacing: 16,
            children: [
              Row(
                spacing: 16,
                children: [
                  tile.leading,
                  _TileText(tile: tile).expanded(),
                  ?tile.trailing,
                ],
              ),
              ?tile.footer,
            ],
          ).padding(all: 16),
        ),
      ),
    );
  }

  Radius _corner(bool isOuter, double pressed) {
    final rest = isOuter ? _outerRadius : _innerRadius;
    final radius = rest + (_pressedRadius - rest) * pressed;
    return .circular(radius.clamp(0, double.infinity));
  }
}

class _TileText extends StatelessWidget {
  const _TileText({required this.tile});

  final Tile tile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .start,
    children: [
      Text(
        tile.title,
        maxLines: 2,
        overflow: .ellipsis,
        style: context.type.titleMediumEmphasized,
      ),
      Text(
        tile.detail,
        style: context.type.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
