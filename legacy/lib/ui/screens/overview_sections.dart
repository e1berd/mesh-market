part of 'overview_screen.dart';

class _Folders extends StatelessWidget {
  const _Folders({required this.folders});
  final List<FolderConfig> folders;
  @override
  Widget build(BuildContext context) {
    final visible = folders.take(3).toList();
    return _Section(
      title: context.t.overview.foldersTitle,
      child: visible.isEmpty
          ? _Empty(
              icon: Icons.folder_open_rounded,
              label: context.t.overview.noFolders,
            )
          : M3ECardList(
              itemCount: visible.length,
              itemBuilder: (_, index) => _FolderRow(visible[index]),
              outerRadius: expressiveListOuterRadius,
              innerRadius: expressiveListInnerRadius,
              gap: expressiveListGap,
              color: context.colors.surfaceContainerHigh,
              padding: EdgeInsets.zero,
              margin: EdgeInsets.zero,
            ),
    );
  }
}

class _FolderRow extends ConsumerWidget {
  const _FolderRow(this.folder);
  final FolderConfig folder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    final shared = peers.any((peer) => folder.peerIds.contains(peer.deviceId));
    final exists =
        ref.watch(folderExistsProvider(folder.localPath)).value ?? false;
    final scanning = ref.watch(folderSizeProvider(folder.id)).isLoading;
    final conflicts =
        ref.watch(folderConflictsProvider(folder.id)).value ?? const [];
    final status = computeFolderStatus(
      exists: exists,
      scanning: scanning,
      hasConflicts: conflicts.isNotEmpty,
      shared: shared,
    );
    final (icon, foreground) = _folderStatusIcon(colors, status);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => showFolderAccessSheet(context, folder),
        child: _Row(
          icon: Icons.folder_rounded,
          background: colors.primaryContainer,
          foreground: colors.onPrimaryContainer,
          title: folder.label,
          subtitle:
              '${folder.peers.length} ${context.t.nav.devices.toLowerCase()}',
          trailing: Icon(icon, color: foreground),
        ),
      ),
    );
  }
}

(IconData, Color) _folderStatusIcon(ColorScheme colors, FolderStatus status) =>
    switch (status) {
      FolderStatus.missing => (Icons.error_rounded, colors.error),
      FolderStatus.conflict => (Icons.warning_amber_rounded, colors.error),
      FolderStatus.unshared => (Icons.person_off_rounded, colors.tertiary),
      FolderStatus.syncing => (Icons.sync_rounded, colors.secondary),
      FolderStatus.synced => (Icons.check_circle_rounded, colors.primary),
    };

class _Recent extends StatelessWidget {
  const _Recent({required this.events, required this.onShowActivity});
  final List<SyncEvent> events;
  final VoidCallback onShowActivity;
  @override
  Widget build(BuildContext context) {
    final visible = events.take(3).toList();
    return _Section(
      title: context.t.overview.recent,
      action: TextButton(
        onPressed: onShowActivity,
        child: Text(context.t.overview.allEvents),
      ),
      child: visible.isEmpty
          ? _Empty(
              icon: Icons.history_rounded,
              label: context.t.overview.noEvents,
            )
          : M3ECardList(
              itemCount: visible.length,
              itemBuilder: (_, index) => _EventRow(visible[index]),
              outerRadius: expressiveListOuterRadius,
              innerRadius: expressiveListInnerRadius,
              gap: expressiveListGap,
              color: context.colors.surfaceContainerHigh,
              padding: EdgeInsets.zero,
              margin: EdgeInsets.zero,
            ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event);
  final SyncEvent event;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final received = event.kind == SyncEventKind.received;
    return _Row(
      icon: received ? Icons.download_done_rounded : Icons.sync_rounded,
      background: received
          ? colors.primaryContainer
          : colors.secondaryContainer,
      foreground: received
          ? colors.onPrimaryContainer
          : colors.onSecondaryContainer,
      title: switch (event.kind) {
        SyncEventKind.received => context.t.activity.eventReceived,
        SyncEventKind.connected => context.t.activity.eventConnected,
        SyncEventKind.connecting => context.t.activity.eventConnecting,
        SyncEventKind.disconnected => context.t.activity.eventDisconnected,
        SyncEventKind.conflict => context.t.activity.eventConflict,
      },
      subtitle: event.path ?? event.peerId ?? 'Mesh Market',
      trailing: Text(
        _time(event.at),
      ).size(11).weight(.w800).color(colors.onSurfaceVariant),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    children: [
      Row(
        children: [
          Text(
            title.toUpperCase(),
          ).size(12).weight(.w800).color(context.colors.primary),
          const Spacer(),
          ?action,
        ],
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;
  final Widget trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        ExpressiveIconContainer(
          icon: icon,
          color: background,
          foregroundColor: foreground,
          size: 48,
          radius: 18,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(title).size(15).weight(.w800),
              const SizedBox(height: 3),
              Text(subtitle)
                  .size(13)
                  .color(context.colors.onSurfaceVariant)
                  .maxLines(1)
                  .overflow(.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 12),
        trailing,
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(expressiveListOuterRadius),
    ),
    child: Row(
      children: [
        Icon(icon, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label).size(13).color(context.colors.onSurfaceVariant),
        ),
      ],
    ),
  );
}

String _time(DateTime value) =>
    '${value.toLocal().hour.toString().padLeft(2, '0')}:${value.toLocal().minute.toString().padLeft(2, '0')}';
