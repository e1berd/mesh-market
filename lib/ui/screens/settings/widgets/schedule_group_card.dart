import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../i18n/strings.g.dart';
import '../../../../state/app_providers.dart';
import '../../../widgets/expressive.dart';
import '../../../widgets/schedule_time_list.dart';
import '../../../widgets/weekday_picker.dart';

class ScheduleGroupCard extends ConsumerWidget {
  const ScheduleGroupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final config = ref.watch(configProvider);
    final notifier = ref.read(configProvider.notifier);
    final t = context.t.schedule;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
          child: Text(
            t.orOnSchedule,
          ).size(11.5).weight(.w800).letterSpacing(.3).color(colors.primary),
        ),
        AnimatedOpacity(
          duration: expressiveFastDuration,
          curve: expressiveCurve,
          opacity: config.syncNow ? .55 : 1,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: .6),
              ),
            ),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            t.onlySelectedDays,
                          ).size(15).weight(.w800),
                          const SizedBox(height: 3),
                          Text(t.onlySelectedDaysHint)
                              .size(12.5)
                              .color(colors.onSurfaceVariant),
                        ],
                      ),
                    ),
                    Switch(
                      value: config.scheduleEnabled,
                      onChanged: notifier.setScheduleEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WeekdayPicker(
                  selected: config.scheduleWeekdays,
                  onChanged: notifier.setScheduleWeekdays,
                ),
                const SizedBox(height: 16),
                const ScheduleTimeList(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
