import 'package:flutter/widgets.dart';

class Perpetual extends StatefulWidget {
  const Perpetual({
    super.key,
    required this.period,
    required this.builder,
    required this.child,
  });

  final Duration period;
  final Widget Function(
    BuildContext context,
    Animation<double> phase,
    Widget child,
  )
  builder;
  final Widget child;

  @override
  State<Perpetual> createState() => _PerpetualState();
}

class _PerpetualState extends State<Perpetual>
    with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _phase.reset();
    } else if (!_phase.isAnimating) {
      _phase.repeat();
    }
  }

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _phase, widget.child);
}
