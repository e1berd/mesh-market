import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

const _stiffness = 380.0;
const _damping = 0.8;
const _travel = 0.12;

class SpringRoute<T> extends PageRouteBuilder<T> {
  SpringRoute({required WidgetBuilder builder})
    : super(
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: _rise,
      );

  static Widget _rise(
    BuildContext context,
    Animation<double> entrance,
    Animation<double> _,
    Widget child,
  ) {
    final fade = FadeTransition(opacity: entrance, child: child);
    if (MediaQuery.disableAnimationsOf(context)) return fade;
    return SlideTransition(
      position: entrance.drive(
        Tween(begin: const Offset(0, _travel), end: .zero),
      ),
      child: fade,
    );
  }

  @override
  Simulation createSimulation({required bool forward}) => SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: _stiffness,
      ratio: _damping,
    ),
    controller?.value ?? 0,
    forward ? 1 : 0,
    controller?.velocity ?? 0,
    snapToEnd: true,
  );
}
