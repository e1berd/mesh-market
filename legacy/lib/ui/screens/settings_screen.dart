import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import '../../state/overview_problems_provider.dart';
import '../widgets/expressive.dart';
import 'settings/appearance_settings_screen.dart';
import 'settings/discovery_settings_screen.dart';
import 'settings/logs_settings_screen.dart';
import 'settings/privacy_settings_screen.dart';
import 'settings/sync_settings_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settings;
    final colors = context.colors;
    final hasMissingAccess =
        ref
            .watch(overviewProblemsProvider)
            .value
            ?.any((p) => p.kind == ProblemKind.missingAccess) ??
        false;

    final entries = [
      _SettingsEntry(
        icon: Icons.palette_rounded,
        title: t.appearance,
        subtitle: t.appearanceSubtitle,
        builder: ({embedded = false}) =>
            AppearanceSettingsScreen(embedded: embedded),
      ),
      _SettingsEntry(
        icon: Icons.sync_rounded,
        title: t.syncTitle,
        subtitle: t.syncSubtitle,
        builder: ({embedded = false}) => SyncSettingsScreen(embedded: embedded),
      ),
      _SettingsEntry(
        icon: Icons.travel_explore_rounded,
        title: t.discovery,
        subtitle: t.discoverySubtitle,
        builder: ({embedded = false}) =>
            DiscoverySettingsScreen(embedded: embedded),
      ),
      _SettingsEntry(
        icon: Icons.shield_rounded,
        title: t.privacy,
        subtitle: t.privacySubtitle,
        showBadge: hasMissingAccess,
        builder: ({embedded = false}) =>
            PrivacySettingsScreen(embedded: embedded),
      ),
      _SettingsEntry(
        icon: Icons.receipt_long_rounded,
        title: t.logsTitle,
        subtitle: t.logsSubtitle,
        builder: ({embedded = false}) => LogsSettingsScreen(embedded: embedded),
      ),
    ];
    final advancedIndex = entries.length;
    Widget advancedBuilder({bool embedded = false}) =>
        DiscoverySettingsScreen(embedded: embedded, expandedAdvanced: true);

    if (context.width >= expressiveMediumBreakpoint) {
      final selected = _selected.clamp(0, advancedIndex);
      return SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: .stretch,
          children: [
            SizedBox(
              width: 400,
              child: ListView(
                padding: expressiveScreenPadding(context).copyWith(right: 12),
                children: [
                  M3ECardList(
                    itemCount: entries.length,
                    itemBuilder: (context, i) => _SettingsRow(
                      entry: entries[i],
                      selected: i == selected,
                    ),
                    onTap: (i) => setState(() => _selected = i),
                    semanticLabelBuilder: (i) => entries[i].title,
                    outerRadius: expressiveListOuterRadius,
                    innerRadius: expressiveListInnerRadius,
                    gap: expressiveListGap,
                    color: colors.surfaceContainerHigh,
                    padding: expressiveListPadding,
                    margin: expressiveListMargin,
                  ),
                  const SizedBox(height: 14),
                  _AdvancedCard(
                    title: t.advanced,
                    subtitle: t.advancedSubtitle,
                    selected: selected == advancedIndex,
                    onTap: () => setState(() => _selected = advancedIndex),
                  ),
                ],
              ),
            ),
            VerticalDivider(width: 1, color: colors.outlineVariant),
            Expanded(
              child: ExpressiveSwitcher(
                alignment: Alignment.topLeft,
                child: KeyedSubtree(
                  key: ValueKey(selected),
                  child: selected == advancedIndex
                      ? advancedBuilder(embedded: true)
                      : entries[selected].builder(embedded: true),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        clipBehavior: Clip.hardEdge,
        child: ExpressiveResponsiveCenter(
          maxWidth: 760,
          padding: expressiveScreenPadding(context).copyWith(bottom: 16),
          child: ExpressiveReveal(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                M3ECardList(
                  itemCount: entries.length,
                  itemBuilder: (context, i) => _SettingsRow(entry: entries[i]),
                  onTap: (i) => context.push(entries[i].builder()),
                  semanticLabelBuilder: (i) => entries[i].title,
                  outerRadius: expressiveListOuterRadius,
                  innerRadius: expressiveListInnerRadius,
                  gap: expressiveListGap,
                  color: colors.surfaceContainerHigh,
                  padding: expressiveListPadding,
                  margin: EdgeInsets.zero,
                ),
                const SizedBox(height: 14),
                _AdvancedCard(
                  title: t.advanced,
                  subtitle: t.advancedSubtitle,
                  onTap: () => context.push(advancedBuilder()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsEntry {
  const _SettingsEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
    this.showBadge = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool showBadge;
  final Widget Function({bool embedded}) builder;
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.entry, this.selected = false});

  final _SettingsEntry entry;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        ExpressiveIconContainer(
          icon: entry.icon,
          color: selected ? colors.primary : colors.secondaryContainer,
          foregroundColor: selected
              ? colors.onPrimary
              : colors.onSecondaryContainer,
        ).padding(right: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(entry.title)
                  .size(16)
                  .weight(.w700)
                  .color(selected ? colors.primary : colors.onSurface),
              Text(entry.subtitle)
                  .size(12)
                  .color(colors.onSurfaceVariant)
                  .maxLines(2)
                  .overflow(.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (entry.showBadge)
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: colors.error,
              shape: BoxShape.circle,
            ),
          )
        else
          Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
      ],
    );
  }
}

class _AdvancedCard extends StatelessWidget {
  const _AdvancedCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.selected = false,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ExpressiveIconContainer(
                icon: Icons.tune_rounded,
                color: selected
                    ? colors.primary
                    : colors.surfaceContainerHighest,
                foregroundColor: selected
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
                size: 44,
                radius: 16,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Text(title)
                            .size(16)
                            .weight(.w700)
                            .color(
                              selected
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                            ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(context.t.settings.advancedBadge)
                              .size(10)
                              .weight(.w800)
                              .color(colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                    Text(subtitle)
                        .size(12)
                        .color(
                          selected
                              ? colors.onPrimaryContainer.withValues(alpha: .8)
                              : colors.onSurfaceVariant,
                        )
                        .maxLines(1)
                        .overflow(.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
