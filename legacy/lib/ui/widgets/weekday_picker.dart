import 'package:declar_ui/declar_ui.dart';

import '../../i18n/strings.g.dart';

class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.t.schedule.weekdayMon,
      context.t.schedule.weekdayTue,
      context.t.schedule.weekdayWed,
      context.t.schedule.weekdayThu,
      context.t.schedule.weekdayFri,
      context.t.schedule.weekdaySat,
      context.t.schedule.weekdaySun,
    ];
    return Row(
      children: [
        for (var weekday = 1; weekday <= 7; weekday++) ...[
          if (weekday > 1) const SizedBox(width: 6),
          Expanded(
            child: _WeekdayChip(
              label: labels[weekday - 1],
              selected: selected.contains(weekday),
              onTap: () {
                final next = {...selected};
                if (next.contains(weekday)) {
                  if (next.length > 1) next.remove(weekday);
                } else {
                  next.add(weekday);
                }
                onChanged(next);
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: selected ? colors.secondaryContainer : colors.surfaceContainerHighest,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(label)
                .size(12)
                .weight(.w800)
                .color(selected ? colors.onSecondaryContainer : colors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
