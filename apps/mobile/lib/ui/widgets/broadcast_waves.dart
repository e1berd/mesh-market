import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'modifiers.dart';
import 'perpetual.dart';

const _reach = 16.0;
const _corner = 40.0;
const _waves = 3;
const _opacity = 0.55;

class BroadcastWaves extends StatelessWidget {
  const BroadcastWaves({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Perpetual(
    period: const Duration(milliseconds: 4500),
    builder: (_, phase, child) => CustomPaint(
      painter: _WavesPainter(phase: phase, color: context.colors.primary),
      child: child,
    ),
    child: RepaintBoundary(child: child).padding(all: _reach),
  );
}

class _WavesPainter extends CustomPainter {
  _WavesPainter({required this.phase, required this.color})
    : super(repaint: phase);

  final Animation<double> phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final card = (Offset.zero & size).deflate(_reach);
    for (var index = 0; index < _waves; index++) {
      final travelled = (phase.value + index / _waves) % 1;
      canvas.drawRRect(
        .fromRectAndRadius(
          card.inflate(_reach * travelled),
          .circular(_corner + _reach * travelled),
        ),
        Paint()
          ..style = .stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: _opacity * (1 - travelled)),
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter old) => color != old.color;
}
