import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../../app/palette.dart';
import '../../app/theme.dart';
import 'modifiers.dart';
import 'springs.dart';

const _height = 60.0;
const _barHeight = 36.0;
const _count = 360 ~/ hueStep;

class HueStrip extends StatelessWidget {
  const HueStrip({super.key, required this.hue, required this.onChanged});

  final int hue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: 'Оттенок своего цвета',
    value: '$hue°',
    increasedValue: '${_shifted(1)}°',
    decreasedValue: '${_shifted(-1)}°',
    onIncrease: () => onChanged(_shifted(1)),
    onDecrease: () => onChanged(_shifted(-1)),
    child: LayoutBuilder(
      builder: (_, area) {
        void choose(Offset at) {
          final index = (at.dx / area.maxWidth * _count).floor();
          final chosen = index.clamp(0, _count - 1) * hueStep;
          if (chosen != hue) onChanged(chosen);
        }

        return GestureDetector(
          behavior: .opaque,
          onTapDown: (details) => choose(details.localPosition),
          onHorizontalDragUpdate: (details) => choose(details.localPosition),
          child: Row(
            spacing: 2,
            children: [
              for (var index = 0; index < _count; index++)
                _bar(context, index).expanded(),
            ],
          ).frame(height: _height),
        );
      },
    ),
  );

  int _shifted(int steps) => (hue + steps * hueStep) % 360;

  Widget _bar(BuildContext context, int index) {
    final color = hueColor(index * hueStep, context.colors.brightness);
    Radius end(bool isEnd) => .circular(isEnd ? _barHeight / 2 : 4);
    return SingleMotionBuilder(
      value: index * hueStep == hue ? 1 : 0,
      motion: context.fastSpring,
      builder: (_, raised, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: .horizontal(
            left: end(index == 0),
            right: end(index == _count - 1),
          ),
        ),
      ).frame(height: _barHeight + (_height - _barHeight) * raised),
    );
  }
}
