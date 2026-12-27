import 'package:flutter/widgets.dart';

extension Modifiers on Widget {
  Widget padding({
    double all = 0,
    double horizontal = 0,
    double vertical = 0,
    double top = 0,
    double bottom = 0,
  }) => Padding(
    padding: .fromLTRB(
      all + horizontal,
      all + vertical + top,
      all + horizontal,
      all + vertical + bottom,
    ),
    child: this,
  );

  Widget expanded() => Expanded(child: this);

  Widget centered() => Center(child: this);

  Widget frame({double? width, double? height}) =>
      SizedBox(width: width, height: height, child: this);

  Widget maxWidth(double width) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width),
    child: this,
  );

  Widget background(Color color, {ShapeBorder shape = const StadiumBorder()}) =>
      DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: shape),
        child: this,
      );
}
