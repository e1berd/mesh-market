import 'package:declar_ui/declar_ui.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:motor/motor.dart';

import '../../../theme.dart';
import '../../../widgets/expressive.dart';

class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key, required this.selectedId, required this.onSelected});

  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: pointThemeSchemes.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 160,
          mainAxisExtent: 92,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          final scheme = pointThemeSchemes[index];
          final selected = scheme.id == selectedId;
          final preview = pointColorScheme(
            Theme.of(context).brightness,
            scheme.id,
          );
          return _PaletteCard(
            scheme: scheme,
            preview: preview,
            selected: selected,
            onTap: () => onSelected(scheme.id),
          );
        },
      ),
    );
  }
}

class _PaletteCard extends StatefulWidget {
  const _PaletteCard({
    required this.scheme,
    required this.preview,
    required this.selected,
    required this.onTap,
  });

  final PointThemeScheme scheme;
  final ColorScheme preview;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PaletteCard> createState() => _PaletteCardState();
}

class _PaletteCardState extends State<_PaletteCard>
    with TickerProviderStateMixin {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  late final SingleMotionController _scaleCtrl;
  late final SingleMotionController _radiusCtrl;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = SingleMotionController(
      motion: M3EMotion.expressiveSpatialFast.toMotion(),
      vsync: this,
      initialValue: _scaleTarget,
    );
    _radiusCtrl = SingleMotionController(
      motion: M3EMotion.expressiveSpatialDefault.toMotion(),
      vsync: this,
      initialValue: _radiusTarget,
    );
  }

  double get _scaleTarget => _pressed
      ? .96
      : _isActive || widget.selected
      ? 1
      : .98;
  double get _radiusTarget => _pressed
      ? 18
      : _isActive || widget.selected
      ? 28
      : 22;
  bool get _isActive => _hovered || _focused || _pressed;

  @override
  void didUpdateWidget(_PaletteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _scaleCtrl.animateTo(_scaleTarget);
      _radiusCtrl.animateTo(_radiusTarget);
    }
  }

  void _updateState() {
    setState(() {});
    _scaleCtrl.animateTo(_scaleTarget);
    _radiusCtrl.animateTo(_radiusTarget);
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _radiusCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final preview = widget.preview;
    final selected = widget.selected;
    final foreground = selected
        ? preview.onSecondaryContainer
        : colors.onSurface;
    final borderColor = selected || _focused
        ? preview.primary
        : _hovered
        ? preview.secondary
        : colors.outlineVariant;
    final stateLayerColor = _pressed
        ? preview.primary.withValues(alpha: .14)
        : _focused
        ? preview.primary.withValues(alpha: .12)
        : _hovered
        ? preview.primary.withValues(alpha: .08)
        : Colors.transparent;

    return Semantics(
      selected: selected,
      button: true,
      label: widget.scheme.name,
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleCtrl, _radiusCtrl]),
        builder: (context, _) {
          final scale = _scaleCtrl.value;
          final radius = _radiusCtrl.value;
          final borderW = selected || _focused ? 2.0 : 1.0;

          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: expressiveFastDuration,
              curve: expressiveCurve,
              decoration: BoxDecoration(
                color: selected
                    ? preview.secondaryContainer
                    : _isActive
                    ? colors.surfaceContainerHigh
                    : colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: borderColor, width: borderW),
                boxShadow: [
                  if (_hovered && !_pressed)
                    BoxShadow(
                      color: preview.primary.withValues(alpha: .10),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  onHover: (v) {
                    _hovered = v;
                    _updateState();
                  },
                  onFocusChange: (v) {
                    _focused = v;
                    _updateState();
                  },
                  onTapDown: (_) {
                    _pressed = true;
                    _updateState();
                  },
                  onTapUp: (_) {
                    _pressed = false;
                    _updateState();
                  },
                  onTapCancel: () {
                    _pressed = false;
                    _updateState();
                  },
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  overlayColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedContainer(
                        duration: expressiveFastDuration,
                        curve: expressiveCurve,
                        color: stateLayerColor,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final compact = constraints.maxWidth < 92;
                                return Row(
                                  children: [
                                    _SwatchStack(
                                      colors: [
                                        preview.primary,
                                        preview.secondary,
                                        preview.tertiary,
                                      ],
                                      compact: compact,
                                    ),
                                    const Spacer(),
                                    ExpressiveSwitcher(
                                      child: selected
                                          ? Icon(
                                              Icons.check_circle_rounded,
                                              key: const ValueKey('selected'),
                                              size: compact ? 18 : 20,
                                              color:
                                                  preview.onSecondaryContainer,
                                            )
                                          : Icon(
                                              widget.scheme.icon,
                                              key: const ValueKey('icon'),
                                              size: compact ? 18 : 20,
                                              color: _isActive
                                                  ? preview.primary
                                                  : colors.onSurfaceVariant,
                                            ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const Spacer(),
                            Text(
                              widget.scheme.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ).size(13).weight(.w800).color(foreground),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SwatchStack extends StatelessWidget {
  const _SwatchStack({required this.colors, required this.compact});

  final List<Color> colors;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 16.0 : 20.0;
    final step = compact ? 11.0 : 14.0;
    final width = size + step * (colors.length - 1);
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < colors.length; i++)
            Positioned(
              left: i * step,
              child: _Swatch(color: colors[i], size: size),
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: .85), width: 2),
      ),
    );
  }
}
