import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../../app/theme.dart';
import '../../bridge/api/model.dart';
import '../format.dart';
import '../tint.dart';
import 'hero_painter.dart';
import 'modifiers.dart';
import 'springs.dart';

const _waitingArc = 0.22;

class TransferHero extends StatefulWidget {
  const TransferHero({super.key, required this.transfer});

  final Transfer transfer;

  @override
  State<TransferHero> createState() => _TransferHeroState();
}

class _TransferHeroState extends State<TransferHero>
    with SingleTickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value = elapsed.inMicroseconds / 1e6,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTicker();
  }

  @override
  void didUpdateWidget(TransferHero old) {
    super.didUpdateWidget(old);
    _updateTicker();
  }

  void _updateTicker() {
    final isMoving =
        !widget.transfer.isFinished && !MediaQuery.disableAnimationsOf(context);
    if (isMoving == _ticker.isActive) return;
    isMoving ? _ticker.start() : _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transfer = widget.transfer;
    final isFinished = transfer.isFinished;
    final isWaiting = !isFinished && transfer.state != .transferring;
    final colors = _colors(context);
    return Semantics(
      label: 'Ход передачи',
      value: '${transfer.percent}%',
      excludeSemantics: true,
      child: SingleMotionBuilder(
        value: isWaiting ? _waitingArc : transfer.progress,
        motion: context.slowSpring,
        builder: (_, progress, _) => SingleMotionBuilder(
          value: isWaiting ? 1 : 0,
          motion: context.spatialSpring,
          builder: (_, waiting, _) => SingleMotionBuilder(
            value: isFinished ? 1 : 0,
            motion: context.fastSpring,
            builder: (_, grown, _) => SingleMotionBuilder(
              value: isFinished ? 1 : 0,
              motion: context.effectsSpring,
              builder: (_, tint, _) => CustomPaint(
                painter: HeroPainter(
                  colors: colors,
                  progress: progress.clamp(0, 1),
                  waiting: waiting.clamp(0, 1),
                  grown: grown,
                  tint: tint.clamp(0, 1),
                  isFailed: isFinished && transfer.state != .completed,
                  seconds: _seconds,
                ),
                child: Opacity(
                  opacity: (1 - tint).clamp(0, 1),
                  child: _Center(transfer: transfer, isWaiting: isWaiting),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  HeroColors _colors(BuildContext context) {
    final colors = context.colors;
    final isFailed =
        widget.transfer.isFinished && widget.transfer.state != .completed;
    final tint = colors.tint(widget.transfer.direction);
    return (
      rest: tint.container,
      accent: isFailed ? colors.error : tint.strong,
      onAccent: isFailed ? colors.onError : tint.onStrong,
      track: Color.lerp(tint.container, tint.strong, 0.25)!,
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.transfer, required this.isWaiting});

  final Transfer transfer;
  final bool isWaiting;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.tint(transfer.direction).onContainer;
    if (isWaiting) {
      final icon = transfer.direction == .incoming
          ? Icons.south_rounded
          : Icons.north_rounded;
      return Icon(icon, size: 72, color: color).centered();
    }
    final number = context.type.displayLargeEmphasized?.copyWith(
      color: color,
      fontSize: 68,
      height: 1,
      fontFeatures: const [.tabularFigures()],
    );
    return Text.rich(
      TextSpan(
        text: '${transfer.percent}',
        children: [TextSpan(text: '%', style: number?.copyWith(fontSize: 34))],
      ),
      style: number,
      textScaler: .noScaling,
    ).centered();
  }
}
