import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import '../../state/app_providers.dart';

String _formatMinutes(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

class ScheduleTimeList extends ConsumerWidget {
  const ScheduleTimeList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final colors = context.colors;
    final times = config.scheduleTimes;
    final duration = context.t.schedule.durationLabel(
      min: context.t.schedule.minutes(n: config.scheduleWindowMinutes),
    );

    return M3ECardList(
      itemCount: times.length + 1,
      outerRadius: 20,
      innerRadius: 4,
      gap: 3,
      color: colors.surfaceContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: EdgeInsets.zero,
      itemBuilder: (context, index) {
        if (index == times.length) {
          return InkWell(
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 12, minute: 0),
              );
              if (picked == null) return;
              notifier.addScheduleTime(picked.hour * 60 + picked.minute);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: colors.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  context.t.schedule.addTime,
                ).size(13).weight(.w800).color(colors.onSurfaceVariant),
              ],
            ),
          );
        }

        final minutes = times[index];
        return InkWell(
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: minutes ~/ 60,
                minute: minutes % 60,
              ),
            );
            if (picked == null) return;
            notifier.updateScheduleTime(
              index,
              picked.hour * 60 + picked.minute,
            );
          },
          child: Row(
            children: [
              Icon(Icons.schedule_rounded, color: colors.primary),
              const SizedBox(width: 12),
              Text(
                _formatMinutes(minutes),
              ).size(14).weight(.w800),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  duration,
                  textAlign: TextAlign.end,
                ).size(12.5).color(colors.onSurfaceVariant),
              ),
              if (times.length > 1)
                IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  onPressed: () => notifier.removeScheduleTime(index),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
            ],
          ),
        );
      },
    );
  }
}
