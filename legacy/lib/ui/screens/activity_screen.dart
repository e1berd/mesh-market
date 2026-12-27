import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import '../../state/events_provider.dart';
import '../../state/peers_provider.dart';
import '../../sync/sync_event.dart';
import '../widgets/activity_event_tile.dart';
import '../widgets/conflict_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/expressive.dart';
import '../widgets/live_transactions.dart';

enum ActivityFilter { all, transfers, connections, problems }

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key, required this.filter});

  final ValueNotifier<ActivityFilter> filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(syncEventsProvider);
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    final names = {for (final peer in peers) peer.deviceId: peer.name};

    return ValueListenableBuilder<ActivityFilter>(
      valueListenable: filter,
      builder: (context, activeFilter, _) => SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            if (expressiveHasBottomNav(context))
              _CompactActivityFilters(
                selected: activeFilter,
                onSelected: (next) => filter.value = next,
              ),
            if (activeFilter != ActivityFilter.problems)
              const LiveTransactions(),
            Expanded(
              child: ExpressiveSwitcher(
                alignment: Alignment.topLeft,
                child: _ActivityBody(
                  key: ValueKey(activeFilter),
                  events: events,
                  names: names,
                  filter: activeFilter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityBody extends ConsumerWidget {
  const _ActivityBody({
    super.key,
    required this.events,
    required this.names,
    required this.filter,
  });

  final List<SyncEvent> events;
  final Map<String, String> names;
  final ActivityFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = <String, List<int>>{};
    for (var i = 0; i < events.length; i++) {
      if (!_matchesFilter(events[i].kind, filter)) continue;
      final at = events[i].at.toLocal();
      final key = '${at.year}-${at.month}-${at.day}';
      groups.putIfAbsent(key, () => []).add(i);
    }

    final screenPadding = expressiveScreenPadding(context);
    final padding = screenPadding.copyWith(
      top: 0,
      bottom: expressiveHasBottomNav(context) ? 12 : screenPadding.bottom,
    );

    if (groups.isEmpty) {
      return Padding(
        padding: padding,
        child: SizedBox(
          width: double.infinity,
          child: EmptyState(
            icon: Icons.history_rounded,
            title: context.t.activity.empty,
            message: context.t.activity.emptyHint,
            containerColor: context.colors.secondaryContainer,
            iconColor: context.colors.onSecondaryContainer,
          ),
        ),
      );
    }

    return ExpressiveReveal(
      child: Padding(
        padding: padding,
        child: ListView(
          key: const ValueKey('activity-list'),
          padding: EdgeInsets.zero,
          children: [
            for (final entry in groups.entries) ...[
              Text(_dayLabel(context, events[entry.value.first].at))
                  .size(12)
                  .weight(.w800)
                  .letterSpacing(.3)
                  .color(context.colors.onSurfaceVariant)
                  .padding(left: 8, top: 6, bottom: 8),
              M3ECardList(
                itemCount: entry.value.length,
                itemBuilder: (context, position) {
                  final index = entry.value[position];
                  final event = events[index];
                  return ActivityHoverSurface(
                    child: Row(
                      children: [
                        Expanded(
                          child: _ActivityEventRow(
                            event: event,
                            names: names,
                            onResolve:
                                event.kind == SyncEventKind.conflict &&
                                    event.folderId != null
                                ? () => showConflictSheet(
                                    context,
                                    event.folderId!,
                                  )
                                : null,
                          ),
                        ),
                        ActivityEventMenu(
                          event: event,
                          onDelete: () => ref
                              .read(syncEventsProvider.notifier)
                              .removeAt(index),
                        ),
                      ],
                    ),
                  );
                },
                outerRadius: expressiveListOuterRadius,
                innerRadius: expressiveListInnerRadius,
                gap: expressiveListGap,
                color: context.colors.surfaceContainerHigh,
                padding: EdgeInsets.zero,
                margin: expressiveHasBottomNav(context)
                    ? EdgeInsets.zero
                    : expressiveListMargin,
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

bool _matchesFilter(SyncEventKind kind, ActivityFilter filter) {
  return switch (filter) {
    ActivityFilter.all => true,
    ActivityFilter.transfers => kind == SyncEventKind.received,
    ActivityFilter.connections =>
      kind == SyncEventKind.connecting ||
          kind == SyncEventKind.connected ||
          kind == SyncEventKind.disconnected,
    ActivityFilter.problems => kind == SyncEventKind.conflict,
  };
}

class _CompactActivityFilters extends StatelessWidget {
  const _CompactActivityFilters({
    required this.selected,
    required this.onSelected,
  });

  final ActivityFilter selected;
  final ValueChanged<ActivityFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.t.activity;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labels = [
            t.filterAll,
            t.filterTransfers,
            t.filterConnections,
            t.filterProblems,
          ];
          final width = _compactFilterSegmentWidth(
            constraints.maxWidth,
            labels.length,
          );
          final showLabels = labels.every(
            (label) => _compactFilterLabelFits(context, label, width),
          );
          return M3EToggleButtonGroup(
            actions: [
              M3EToggleButtonGroupAction(
                icon: const Icon(Icons.list_alt_rounded),
                label: showLabels ? Text(labels[0]) : null,
                semanticLabel: labels[0],
                tooltip: labels[0],
                width: width,
              ),
              M3EToggleButtonGroupAction(
                icon: const Icon(Icons.swap_vert_rounded),
                label: showLabels ? Text(labels[1]) : null,
                semanticLabel: labels[1],
                tooltip: labels[1],
                width: width,
              ),
              M3EToggleButtonGroupAction(
                icon: const Icon(Icons.link_rounded),
                label: showLabels ? Text(labels[2]) : null,
                semanticLabel: labels[2],
                tooltip: labels[2],
                width: width,
              ),
              M3EToggleButtonGroupAction(
                icon: const Icon(Icons.warning_amber_rounded),
                label: showLabels ? Text(labels[3]) : null,
                semanticLabel: labels[3],
                tooltip: labels[3],
                width: width,
              ),
            ],
            type: .connected,
            size: .sm,
            style: .tonal,
            overflow: M3EButtonGroupOverflow.none,
            selectedIndex: selected.index,
            onSelectedIndexChanged: (index) {
              if (index != null) onSelected(ActivityFilter.values[index]);
            },
          );
        },
      ),
    );
  }
}

bool _compactFilterLabelFits(
  BuildContext context,
  String label,
  double buttonWidth,
) {
  final painter = TextPainter(
    text: TextSpan(text: label, style: Theme.of(context).textTheme.labelLarge),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  return painter.width + 52 <= buttonWidth;
}

double _compactFilterSegmentWidth(double maxWidth, int count) {
  const connectedGap = 2.0;
  const focusRingSlack = 4.0;
  return (maxWidth - (count - 1) * connectedGap - focusRingSlack) / count;
}

class _ActivityEventRow extends StatelessWidget {
  const _ActivityEventRow({
    required this.event,
    required this.names,
    this.onResolve,
  });

  final SyncEvent event;
  final Map<String, String> names;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, background, foreground) = _appearance(context, event.kind);
    final peer = event.peerId == null
        ? null
        : names[event.peerId] ?? event.peerId;
    final transport = event.transport == null
        ? null
        : _transportLabel(context, event.transport!);
    final details = [?event.path, ?peer];

    return Row(
      crossAxisAlignment: .start,
      children: [
        ExpressiveIconContainer(
          icon: icon,
          color: background,
          foregroundColor: foreground,
          size: 52,
          radius: 18,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                crossAxisAlignment: .start,
                children: [
                  Expanded(
                    child: Text(
                      _title(context, event.kind),
                    ).size(15).weight(.w800).color(colors.onSurface),
                  ),
                  const SizedBox(width: 10),
                  _TimePill(time: _time(event.at)),
                ],
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(details.join(' · '))
                    .size(13)
                    .color(colors.onSurfaceVariant)
                    .maxLines(2)
                    .overflow(.ellipsis),
              ],
              if (transport != null) ...[
                const SizedBox(height: 10),
                ExpressiveStatusPill(
                  label: transport,
                  icon: _transportIcon(event.transport!),
                  color: colors.surfaceContainerHighest,
                  foregroundColor: colors.onSurfaceVariant,
                ),
              ],
              if (onResolve != null) ...[
                const SizedBox(height: 10),
                M3EButton.icon(
                  onPressed: onResolve,
                  icon: const Icon(Icons.merge_type_rounded),
                  label: Text(context.t.activity.actionResolve),
                  style: .tonal,
                  size: .sm,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _dayLabel(BuildContext context, DateTime at) {
  final local = at.toLocal();
  final now = DateTime.now();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return context.t.activity.today;
  }
  return '${local.day.toString().padLeft(2, '0')}.'
      '${local.month.toString().padLeft(2, '0')}.${local.year}';
}

class _TimePill extends StatelessWidget {
  const _TimePill({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(time).size(11).weight(.w800).color(colors.onSurfaceVariant),
    );
  }
}

String _title(BuildContext context, SyncEventKind kind) => switch (kind) {
  SyncEventKind.connecting => context.t.activity.eventConnecting,
  SyncEventKind.connected => context.t.activity.eventConnected,
  SyncEventKind.disconnected => context.t.activity.eventDisconnected,
  SyncEventKind.received => context.t.activity.eventReceived,
  SyncEventKind.conflict => context.t.activity.eventConflict,
};

String _transportLabel(BuildContext context, String transport) =>
    switch (transport) {
      'tcp' => context.t.activity.transportTcp,
      'lan' => context.t.activity.transportLan,
      'wifi-direct' => context.t.activity.transportWifiDirect,
      'multipeer' => context.t.activity.transportMultipeer,
      'wifi-aware' => context.t.activity.transportWifiAware,
      'bluetooth' => context.t.activity.transportBluetooth,
      _ => transport,
    };

IconData _transportIcon(String transport) => switch (transport) {
  'tcp' => Icons.settings_ethernet_rounded,
  'lan' => Icons.router_rounded,
  'wifi-direct' => Icons.wifi_tethering_rounded,
  'multipeer' => Icons.devices_rounded,
  'wifi-aware' => Icons.cell_tower_rounded,
  'bluetooth' => Icons.bluetooth_rounded,
  _ => Icons.hub_rounded,
};

String _time(DateTime at) {
  final local = at.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

(IconData, Color, Color) _appearance(BuildContext context, SyncEventKind kind) {
  final colors = context.colors;
  return switch (kind) {
    SyncEventKind.connecting => (
      Icons.sync_rounded,
      colors.secondaryContainer,
      colors.onSecondaryContainer,
    ),
    SyncEventKind.received => (
      Icons.download_done_rounded,
      colors.primaryContainer,
      colors.onPrimaryContainer,
    ),
    SyncEventKind.conflict => (
      Icons.warning_amber_rounded,
      colors.errorContainer,
      colors.onErrorContainer,
    ),
    SyncEventKind.connected => (
      Icons.link_rounded,
      colors.tertiaryContainer,
      colors.onTertiaryContainer,
    ),
    SyncEventKind.disconnected => (
      Icons.link_off_rounded,
      colors.surfaceContainerHighest,
      colors.onSurfaceVariant,
    ),
  };
}
