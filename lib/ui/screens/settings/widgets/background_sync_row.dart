import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../i18n/strings.g.dart';
import '../../../../state/app_providers.dart';

class BackgroundSyncRow extends ConsumerWidget {
  const BackgroundSyncRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final config = ref.watch(configProvider);
    final t = context.t.schedule;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(Icons.battery_saver_rounded, color: colors.onSurfaceVariant),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(t.backgroundTitle).size(14.5).weight(.w800),
                const SizedBox(height: 2),
                Text(t.backgroundHint)
                    .size(12)
                    .color(colors.onSurfaceVariant),
              ],
            ),
          ),
          Switch(
            value: config.syncInBackground,
            onChanged: ref.read(configProvider.notifier).toggleBackground,
          ),
        ],
      ),
    );
  }
}
