import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

const _eyeSide = 7;
const _eyeRadius = 2.2;

class QrPainter extends CustomPainter {
  QrPainter({required this.text, required this.ink, required this.paper})
    : _image = QrImage(
        QrCode.fromData(data: text, errorCorrectLevel: QrErrorCorrectLevel.L),
      );

  final String text;
  final Color ink;
  final Color paper;
  final QrImage _image;

  int get _side => _image.moduleCount;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _side);
    final dots = Path();
    for (var row = 0; row < _side; row++) {
      for (var column = 0; column < _side; column++) {
        if (_isDot(row, column)) dots.addRRect(_dot(row, column));
      }
    }
    canvas.drawPath(dots, Paint()..color = ink);
    final far = (_side - _eyeSide).toDouble();
    for (final corner in [Offset.zero, Offset(far, 0), Offset(0, far)]) {
      _paintEye(canvas, corner);
    }
  }

  void _paintEye(Canvas canvas, Offset corner) {
    final eye = corner & const Size.square(_eyeSide * 1.0);
    for (final (inset, color) in [(0.0, ink), (1.0, paper), (2.0, ink)]) {
      final layer = eye.deflate(inset);
      final radius = Radius.circular(_eyeRadius * layer.width / _eyeSide);
      canvas.drawRRect(
        .fromRectAndRadius(layer, radius),
        Paint()..color = color,
      );
    }
  }

  RRect _dot(int row, int column) {
    final above = _isDot(row - 1, column);
    final below = _isDot(row + 1, column);
    final before = _isDot(row, column - 1);
    final after = _isDot(row, column + 1);
    Radius corner(bool isJoined) => isJoined ? .zero : const .circular(0.5);
    return .fromRectAndCorners(
      .fromLTRB(
        column.toDouble(),
        row.toDouble(),
        column + (after ? 1.02 : 1),
        row + (below ? 1.02 : 1),
      ),
      topLeft: corner(above || before),
      topRight: corner(above || after),
      bottomLeft: corner(below || before),
      bottomRight: corner(below || after),
    );
  }

  bool _isDot(int row, int column) {
    if (row < 0 || column < 0 || row >= _side || column >= _side) return false;
    final far = _side - _eyeSide;
    final isEye =
        (row < _eyeSide && (column < _eyeSide || column >= far)) ||
        (row >= far && column < _eyeSide);
    return !isEye && _image.isDark(row, column);
  }

  @override
  bool shouldRepaint(QrPainter old) =>
      text != old.text || ink != old.ink || paper != old.paper;
}
