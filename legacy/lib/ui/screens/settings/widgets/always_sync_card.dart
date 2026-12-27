import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../i18n/strings.g.dart';
import '../../../../state/app_providers.dart';
import '../../../widgets/expressive.dart';

class AlwaysSyncCard extends ConsumerWidget {
  const AlwaysSyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final config = ref.watch(configProvider);
    final t = context.t.schedule;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          ExpressiveIconContainer(
            icon: Icons.bolt_rounded,
            color: colors.primary,
            foregroundColor: colors.onPrimary,
            size: 56,
            radius: 20,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(t.alwaysTitle).size(18).weight(.w800).color(
                  colors.onPrimaryContainer,
                ),
                const SizedBox(height: 3),
                Text(t.alwaysHint)
                    .size(12.5)
                    .color(colors.onPrimaryContainer.withValues(alpha: .85)),
              ],
            ),
          ),
          Switch(
            value: config.syncNow,
            onChanged: ref.read(configProvider.notifier).setSyncNow,
          ),
        ],
      ),
    );
  }
}
