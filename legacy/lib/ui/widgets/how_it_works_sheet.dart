import 'package:declar_ui/declar_ui.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import 'expressive.dart';

Future<void> showHowItWorksSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _HowItWorksSheet(),
  );
}

class _HowItWorksSheet extends StatelessWidget {
  const _HowItWorksSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.overview;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 14,
          children: [
            Row(
              children: [
                ExpressiveIconContainer(
                  icon: Icons.hub_rounded,
                  color: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  size: 52,
                  radius: 18,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(t.howItWorks).size(20).weight(.w800),
                ),
              ],
            ),
            Text(t.howItWorksBody1).size(14).color(colors.onSurfaceVariant),
            Text(t.howItWorksBody2).size(14).color(colors.onSurfaceVariant),
            Text(t.howItWorksBody3).size(14).color(colors.onSurfaceVariant),
            const SizedBox(height: 4),
            M3EButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.t.folders.done),
            ),
          ],
        ),
      ),
    );
  }
}
