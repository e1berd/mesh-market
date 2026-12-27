import 'dart:math';

import 'package:flutter/widgets.dart';

const _designSide = 300.0;
const _ringRadius = 131.0;
const _ringStroke = 11.0;
const _ringWaves = 16;
const _ringAmplitude = 5.0;
const _ringGap = 0.13;
const _flatEnds = 0.06;
const _restingRadius = 98.0;
const _growth = 36.0;
const _finalRotation = 0.39;
const _markStroke = 19.0;
const _outlinePoints = 240;
const _turn = 2 * pi;

typedef HeroColors = ({Color rest, Color accent, Color onAccent, Color track});

class HeroPainter extends CustomPainter {
  HeroPainter({
    required this.colors,
    required this.progress,
    required this.waiting,
    required this.grown,
    required this.tint,
    required this.isFailed,
    required this.seconds,
  }) : super(repaint: seconds);

  final HeroColors colors;
  final double progress;
  final double waiting;
  final double grown;
  final double tint;
  final bool isFailed;
  final ValueNotifier<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / _designSide);
    _paintShape(canvas);
    _paintRing(canvas);
    _paintMark(canvas);
  }

  void _paintShape(Canvas canvas) {
    final radius = _restingRadius + _growth * grown;
    final cookie = 0.04 * (1 - grown);
    final sunny = isFailed ? 0 : 0.075 * grown;
    final outline = [
      for (var step = 0; step < _outlinePoints; step++)
        _shapePoint(_turn * step / _outlinePoints, radius, cookie, sunny),
    ];
    canvas.drawPath(
      Path()..addPolygon(outline, true),
      Paint()..color = Color.lerp(colors.rest, colors.accent, tint)!,
    );
  }

  Offset _shapePoint(double angle, double radius, num cookie, num sunny) {
    final ripple = cookie * cos(12 * angle) + sunny * cos(8 * angle);
    return _polar(radius * (1 + ripple), angle + _finalRotation * grown);
  }

  void _paintRing(Canvas canvas) {
    final opacity = 1 - tint * 2;
    if (opacity <= 0) return;
    final spin = waiting * (seconds.value / 2.4 % 1) * _turn;
    final wave = seconds.value / 1.6 % 1 * _turn;
    final end = progress * _turn;
    final calm = (min(progress, 1 - progress) / _flatEnds).clamp(0, 1);
    final trackStart = min(_turn, end + _ringGap);
    const trackEnd = _turn - _ringGap;
    if (trackStart < trackEnd) {
      canvas.drawPath(
        _arc(trackStart, trackEnd, (angle) => _ringRadius, spin),
        _stroke(colors.track.withValues(alpha: opacity), _ringStroke),
      );
    }
    canvas.drawPath(
      _arc(
        0,
        max(end, 0.01),
        (angle) =>
            _ringRadius +
            _ringAmplitude * calm * sin(angle * _ringWaves - wave),
        spin,
      ),
      _stroke(colors.accent.withValues(alpha: opacity), _ringStroke),
    );
  }

  void _paintMark(Canvas canvas) {
    final drawn = ((grown - 0.35) / 0.65).clamp(0.0, 1.0);
    if (drawn == 0) return;
    final mark = Path();
    if (isFailed) {
      mark
        ..moveTo(-34, -34)
        ..lineTo(34, 34)
        ..moveTo(34, -34)
        ..lineTo(-34, 34);
    } else {
      mark
        ..moveTo(-46, 4)
        ..lineTo(-15, 35)
        ..lineTo(47, -31);
    }
    final paint = _stroke(colors.onAccent, _markStroke);
    for (final line in mark.computeMetrics()) {
      canvas.drawPath(line.extractPath(0, line.length * drawn), paint);
    }
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = .stroke
    ..strokeWidth = width
    ..strokeCap = .round
    ..strokeJoin = .round;

  Path _arc(
    double from,
    double to,
    double Function(double angle) radius,
    double spin,
  ) {
    final steps = max(1, ((to - from) / _turn * _outlinePoints).ceil());
    final points = [
      for (var step = 0; step <= steps; step++)
        from + (to - from) * step / steps,
    ];
    return Path()..addPolygon([
      for (final angle in points) _polar(radius(angle), angle + spin),
    ], false);
  }

  Offset _polar(double radius, double angle) =>
      Offset.fromDirection(angle - pi / 2, radius);

  @override
  bool shouldRepaint(HeroPainter old) =>
      colors != old.colors ||
      progress != old.progress ||
      waiting != old.waiting ||
      grown != old.grown ||
      tint != old.tint ||
      isFailed != old.isFailed;
}
