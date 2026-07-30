import 'package:declar_ui/declar_ui.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import '../widgets/expressive.dart';
import '../widgets/how_it_works_sheet.dart';

class OverviewOnboarding extends StatelessWidget {
  const OverviewOnboarding({super.key, required this.onLinkDevice});

  final VoidCallback onLinkDevice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.overview;
    final padding = expressiveScreenPadding(context).copyWith(top: 12);

    return ListView(
      padding: padding,
      children: [
        ExpressiveReveal(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    ExpressiveIconContainer(
                      icon: Icons.waving_hand_rounded,
                      color: colors.primary,
                      foregroundColor: colors.onPrimary,
                      size: 64,
                      radius: 22,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t.onboardingHeadline,
                    ).size(26).weight(.w800).color(colors.onPrimaryContainer),
                    const SizedBox(height: 8),
                    Text(t.onboardingBody).size(14).color(
                      colors.onPrimaryContainer.withValues(alpha: .85),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              M3ECardList(
                itemCount: 2,
                outerRadius: 24,
                innerRadius: 4,
                gap: 3,
                color: colors.surfaceContainerHigh,
                padding: const EdgeInsets.all(18),
                margin: EdgeInsets.zero,
                itemBuilder: (context, index) => index == 0
                    ? _OnboardingStep(
                        number: 1,
                        title: t.onboardingStep1Title,
                        body: t.onboardingStep1Body,
                      )
                    : Opacity(
                        opacity: .55,
                        child: IgnorePointer(
                          child: _OnboardingStep(
                            number: 2,
                            title: t.onboardingStep2Title,
                            body: t.onboardingStep2Body,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              M3EButton(
                onPressed: onLinkDevice,
                size: .lg,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: .min,
                  children: [
                    const Icon(Icons.add_link_rounded, size: 20),
                    const SizedBox(width: 10),
                    Text(context.t.overview.linkDevice),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => showHowItWorksSheet(context),
                  child: Text(t.howItWorks),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = number == 1;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active ? colors.primary : colors.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('$number').size(18).weight(.w800).color(
              active ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(title).size(16).weight(.w800),
              const SizedBox(height: 3),
              Text(body).size(12.5).color(colors.onSurfaceVariant),
            ],
          ),
        ),
      ],
    );
  }
}
