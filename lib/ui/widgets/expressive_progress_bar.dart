import 'package:declar_ui/declar_ui.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:motor/motor.dart';

/// Reusable Material 3 Expressive transfer progress.
///
/// Determinate progress uses a rounded track, a spring-animated fill and the
/// terminal activity dot used by the redesign. A null value shows an
/// indeterminate Material progress indicator.
class ExpressiveProgressBar extends StatefulWidget {
  const ExpressiveProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.trackColor,
    this.showActivityDot = true,
  });

  final double? value;
  final double height;
  final Color? color;
  final Color? trackColor;
  final bool showActivityDot;

  @override
  State<ExpressiveProgressBar> createState() => _ExpressiveProgressBarState();
}

class _ExpressiveProgressBarState extends State<ExpressiveProgressBar>
    with SingleTickerProviderStateMixin {
  late final SingleMotionController _motion;

  @override
  void initState() {
    super.initState();
    _motion = SingleMotionController(
      motion: M3EMotion.expressiveSpatialDefault.toMotion(),
      vsync: this,
      initialValue: _target,
    );
  }

  double get _target => (widget.value ?? 0).clamp(0.0, 1.0);

  @override
  void didUpdateWidget(covariant ExpressiveProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != null) {
      _motion.animateTo(_target);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = widget.color ?? colors.primary;
    final background = widget.trackColor ?? colors.surfaceContainerHighest;

    if (widget.value == null) {
      return LinearProgressIndicator(
        minHeight: widget.height,
        borderRadius: BorderRadius.circular(100),
        backgroundColor: background,
        color: foreground,
      );
    }

    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) => Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: SizedBox(
                height: widget.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: background),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: _motion.value.clamp(0.0, 1.0),
                        child: ColoredBox(color: foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.showActivityDot) ...[
            const SizedBox(width: 6),
            Container(
              width: widget.height,
              height: widget.height,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
