import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart';

extension Springs on BuildContext {
  Motion get spatialSpring =>
      _unlessReduced(const MaterialSpringMotion.expressiveSpatialDefault());

  Motion get fastSpring =>
      _unlessReduced(const MaterialSpringMotion.expressiveSpatialFast());

  Motion get slowSpring =>
      _unlessReduced(const MaterialSpringMotion.expressiveSpatialSlow());

  Motion get effectsSpring =>
      _unlessReduced(const MaterialSpringMotion.expressiveEffectsDefault());

  Motion _unlessReduced(Motion motion) =>
      MediaQuery.disableAnimationsOf(this) ? const Motion.instant() : motion;
}

class SpringIn extends StatelessWidget {
  const SpringIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleMotionBuilder(
      from: 0,
      value: 1,
      motion: context.spatialSpring,
      builder: (_, progress, child) => Opacity(
        opacity: progress.clamp(0, 1),
        child: Transform.scale(scale: 0.9 + 0.1 * progress, child: child),
      ),
      child: child,
    );
  }
}
