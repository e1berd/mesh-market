import 'package:declar_ui/declar_ui.dart';
import 'package:expressive_loading_indicator/expressive_loading_indicator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../core/byte_size.dart';
import '../../core/models.dart';
import '../../core/pairing.dart';
import '../../i18n/strings.g.dart';
import '../../platform/open_path.dart';
import '../../state/conflicts_provider.dart';
import '../../state/folder_status.dart';
import '../../state/folders_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/sync_progress_provider.dart';
import '../../sync/sync_event.dart';
import '../widgets/add_folder_action.dart';
import '../widgets/conflict_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/expressive.dart';
import '../widgets/expressive_progress_bar.dart';
import '../widgets/folder_access_sheet.dart';
import '../widgets/m3e_options_menu.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      top: false,
      child: ExpressiveSwitcher(child: _foldersBody(context, ref)),
    );
  }

  Widget _foldersBody(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(foldersProvider);
    final colors = context.colors;

    return folders.when(
      loading: () => const Center(
        key: ValueKey('folders-loading'),
        child: CircularProgressIndicator(),
      ),
      error: (error, _) => EmptyState(
        key: const ValueKey('folders-error'),
        icon: Icons.error_outline_rounded,
        title: context.t.folders.errorLoad,
        message: '$error',
      ),
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(
            key: const ValueKey('folders-empty'),
            icon: Icons.create_new_folder_rounded,
            title: context.t.folders.empty,
            message: context.t.folders.emptyHint,
            action: M3EButton.icon(
              onPressed: () => addFolderFlow(context),
              icon: const Icon(Icons.create_new_folder_rounded),
              label: Text(context.t.folders.add),
            ),
          );
        }

        if (MediaQuery.sizeOf(context).width >= expressiveMediumBreakpoint) {
          return SizedBox.expand(
            child: ExpressiveSwitcher(
              alignment: Alignment.topLeft,
              child: _DesktopFolderGrid(
                key: ValueKey(list.map((folder) => folder.id).join('|')),
                folders: list,
              ),
            ),
          );
        }

        return M3EDismissibleCardList(
          key: const ValueKey('folders-list'),
          itemCount: list.length,
          itemBuilder: (ctx, i) => _FolderTile(
            folder: list[i],
            showRemove: false,
            onRemove: () =>
                ref.read(foldersProvider.notifier).remove(list[i].id),
          ),
          onDismiss: (i, _) async {
            await ref.read(foldersProvider.notifier).remove(list[i].id);
            return true;
          },
          style: M3EDismissibleCardStyle(
            outerRadius: expressiveListOuterRadius,
            innerRadius: expressiveListInnerRadius,
            gap: expressiveListGap,
            color: colors.surfaceContainerHigh,
            padding: expressiveListPadding,
            margin: expressiveListMargin,
            backgroundBorderRadius: expressiveListOuterRadius,
            secondaryBackgroundBorderRadius: expressiveListOuterRadius,
            background: _deleteBackground(context, Alignment.centerLeft),
            secondaryBackground: _deleteBackground(
              context,
              Alignment.centerRight,
            ),
          ),
          listPadding: EdgeInsets.only(
            top: expressiveScreenPadding(context).top,
            bottom: expressiveScreenPadding(context).bottom,
          ),
        );
      },
    );
  }

  Widget _deleteBackground(BuildContext context, Alignment alignment) {
    final colors = context.colors;
    return Container(
      alignment: alignment,
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(32),
      ),
      child: OverflowBox(
        alignment: alignment,
        minWidth: 0,
        maxWidth: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Row(
            mainAxisSize: .min,
            children: [
              Icon(Icons.delete_rounded, color: colors.onErrorContainer),
              const SizedBox(width: 10),
              Text(
                context.t.folders.remove,
              ).size(14).weight(.w700).color(colors.onErrorContainer),
            ],
          ),
        ),
      ),
    );
  }
}

class _FolderTile extends ConsumerStatefulWidget {
  const _FolderTile({
    required this.folder,
    required this.onRemove,
    required this.showRemove,
  });

  final FolderConfig folder;
  final Future<void> Function() onRemove;
  final bool showRemove;

  @override
  ConsumerState<_FolderTile> createState() => _FolderTileState();
}

class _FolderTileState extends ConsumerState<_FolderTile> {
  bool _scanning = false;

  Future<void> _syncNow() async {
    if (_scanning) return;
    if (mounted) setState(() => _scanning = true);
    try {
      await ref.read(foldersProvider.notifier).syncNow(widget.folder);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folder = widget.folder;
    final size = ref.watch(folderSizeProvider(folder.id));
    final conflicts =
        ref.watch(folderConflictsProvider(folder.id)).value ?? const [];
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    final shared = peers.any((peer) => folder.peerIds.contains(peer.deviceId));
    final colors = context.colors;
    final exists =
        ref.watch(folderExistsProvider(folder.localPath)).value ?? false;
    final scanning = _scanning || size.isLoading;
    final progress = ref
        .watch(syncProgressProvider)
        .values
        .where((entry) => entry.folderId == folder.id)
        .firstOrNull;
    final status = computeFolderStatus(
      exists: exists,
      scanning: scanning,
      hasConflicts: conflicts.isNotEmpty,
      shared: shared,
    );
    final (statusIcon, statusColor, statusForeground) = _statusAppearance(
      colors,
      status,
      progress,
    );

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            ExpressiveIconContainer(
              icon: Icons.folder_rounded,
              color: shared
                  ? colors.primaryContainer
                  : colors.tertiaryContainer,
              foregroundColor: shared
                  ? colors.onPrimaryContainer
                  : colors.onTertiaryContainer,
              size: 52,
              radius: 18,
            ).padding(right: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    folder.label,
                  ).size(17).weight(.w800).maxLines(1).overflow(.ellipsis),
                  Text(folder.localPath)
                      .size(12)
                      .color(colors.onSurfaceVariant)
                      .maxLines(1)
                      .overflow(.ellipsis),
                ],
              ),
            ),
            IconButton(
              tooltip: context.t.folders.openFolder,
              onPressed: () => _openFolder(context, folder),
              icon: const Icon(Icons.folder_open_rounded),
            ),
            M3EOptionsMenu(
              tooltip: context.t.activity.options,
              actions: [
                M3EMenuAction(
                  icon: Icons.sync_rounded,
                  label: context.t.folders.syncNow,
                  onSelected: _syncNow,
                ),
                if (widget.showRemove)
                  M3EMenuAction(
                    icon: Icons.delete_outline_rounded,
                    label: context.t.folders.remove,
                    onSelected: widget.onRemove,
                    destructive: true,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (shared) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(statusIcon, size: 20, color: statusForeground),
                const SizedBox(width: 8),
                Expanded(
                  child: ExpressiveSwitcher(
                    child: status == FolderStatus.syncing
                        ? _SyncingStatus(
                            key: const ValueKey('folder-syncing'),
                            progress: progress,
                            foreground: statusForeground,
                          )
                        : Text(
                            exists
                                ? size.when(
                                    data: (n) => context.t.folders.upToDate(
                                      size: n == 0
                                          ? context.t.folders.folderSize(
                                              n: 0,
                                              size: '',
                                            )
                                          : formatBytes(n, [
                                              'B',
                                              'KB',
                                              'MB',
                                              'GB',
                                              'TB',
                                            ]),
                                    ),
                                    loading: () => context.t.folders.scanning,
                                    error: (_, _) => '-',
                                  )
                                : context.t.folders.localMissing,
                            key: ValueKey('folder-size-${size.value}'),
                          ).size(13).weight(.w800).color(statusForeground),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        _FolderAccessSummary(
          folder: folder,
          peers: peers,
          onManage: () => showFolderAccessSheet(context, folder),
        ),
        if (conflicts.isNotEmpty) ...[
          const SizedBox(height: 10),
          Material(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => showConflictSheet(context, folder.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: colors.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.t.folders.conflicts(n: conflicts.length),
                      ).size(14).weight(.w800).color(colors.onErrorContainer),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onErrorContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openFolder(BuildContext context, FolderConfig folder) async {
    final opened = await openFolderInFileManager(folder.localPath);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t.folders.openFailed)));
    }
  }
}

(IconData, Color, Color) _statusAppearance(
  ColorScheme colors,
  FolderStatus status,
  SyncProgress? progress,
) => switch (status) {
  FolderStatus.missing => (
    Icons.folder_off_rounded,
    colors.errorContainer,
    colors.onErrorContainer,
  ),
  FolderStatus.conflict => (
    Icons.warning_amber_rounded,
    colors.errorContainer,
    colors.onErrorContainer,
  ),
  FolderStatus.unshared => (
    Icons.person_off_rounded,
    colors.tertiaryContainer,
    colors.onTertiaryContainer,
  ),
  FolderStatus.syncing => (
    progress?.direction == SyncDirection.outgoing
        ? Icons.north_rounded
        : Icons.south_rounded,
    colors.secondaryContainer,
    colors.onSecondaryContainer,
  ),
  FolderStatus.synced => (
    Icons.check_circle_rounded,
    colors.primaryContainer,
    colors.onPrimaryContainer,
  ),
};

class _SyncingStatus extends StatelessWidget {
  const _SyncingStatus({
    super.key,
    required this.progress,
    required this.foreground,
  });

  final SyncProgress? progress;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final known = progress != null && progress!.total > 0;
    final label = known
        ? context.t.folders.upToDate(
            size: '${progress!.done}/${progress!.total}',
          )
        : context.t.folders.scanning;
    return Row(
      mainAxisSize: .min,
      children: [
        if (known)
          Expanded(
            child: ExpressiveProgressBar(
              value: progress!.done / progress!.total,
              color: foreground,
              trackColor: foreground.withValues(alpha: .2),
            ),
          )
        else
          const ExpressiveLoadingIndicator(
            constraints: BoxConstraints.tightFor(width: 18, height: 18),
          ),
        const SizedBox(width: 10),
        Text(label).size(13).weight(.w800).color(foreground),
      ],
    );
  }
}

class _FolderAccessSummary extends StatelessWidget {
  const _FolderAccessSummary({
    required this.folder,
    required this.peers,
    required this.onManage,
  });

  final FolderConfig folder;
  final List<PairingPayload> peers;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final allowed = [
      for (final peer in peers)
        if (folder.peerIds.contains(peer.deviceId)) peer.name,
    ];
    final shared = allowed.isNotEmpty;
    final background = shared
        ? colors.surfaceContainer
        : colors.tertiaryContainer;
    final foreground = shared ? colors.onSurface : colors.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            shared ? Icons.group_rounded : Icons.person_off_rounded,
            color: shared ? colors.primary : foreground,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  shared
                      ? context.t.folders.accessSummary(
                          n: allowed.length,
                          count: allowed.length,
                        )
                      : context.t.folders.notShared,
                ).size(13).weight(.w800).color(foreground),
                const SizedBox(height: 2),
                Text(
                      shared
                          ? allowed.join(', ')
                          : context.t.folders.notSharedHint,
                    )
                    .size(12)
                    .color(
                      shared
                          ? colors.onSurfaceVariant
                          : foreground.withValues(alpha: .82),
                    )
                    .maxLines(1)
                    .overflow(.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (shared)
            M3EButton(
              onPressed: onManage,
              style: .tonal,
              size: .sm,
              child: Text(context.t.folders.manageAccess),
            )
          else
            M3EButton(
              onPressed: onManage,
              size: M3EButtonSize.custom(height: 38, hPadding: 16),
              decoration: M3EButtonDecoration.styleFrom(
                backgroundColor: colors.onTertiaryContainer,
                foregroundColor: colors.tertiaryContainer,
              ),
              child: Text(context.t.folders.chooseDevices),
            ),
        ],
      ),
    );
  }
}

class _DesktopFolderGrid extends ConsumerWidget {
  const _DesktopFolderGrid({super.key, required this.folders});

  final List<FolderConfig> folders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final peerIds = {
          for (final peer in ref.watch(pairedPeersProvider).value ?? const [])
            peer.deviceId,
        };
        final padding = expressiveScreenPadding(context);
        const gap = 16.0;
        final available = _desktopGridAvailable(constraints.maxWidth, padding);
        final columns = _desktopGridColumns(available);
        final contentWidth = _desktopGridWidth(constraints.maxWidth, padding);
        final tileWidth = (contentWidth - gap * (columns - 1)) / columns;

        return SingleChildScrollView(
          key: const ValueKey('folders-grid'),
          padding: padding,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: contentWidth,
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final folder in folders)
                    SizedBox(
                      width: tileWidth,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 228),
                        child: ExpressivePanel(
                          padding: const EdgeInsets.all(20),
                          borderColor: folder.peerIds.any(peerIds.contains)
                              ? null
                              : context.colors.tertiary,
                          child: _FolderTile(
                            folder: folder,
                            showRemove: true,
                            onRemove: () async {
                              await ref
                                  .read(foldersProvider.notifier)
                                  .remove(folder.id);
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

double _desktopGridAvailable(double maxWidth, EdgeInsets padding) {
  final available = maxWidth - padding.horizontal;
  return available <= 0 ? 0 : available;
}

int _desktopGridColumns(double available) {
  const minTileWidth = 360.0;
  const gap = 16.0;
  final threeColumnsWidth = minTileWidth * 3 + gap * 2;
  return available >= threeColumnsWidth ? 3 : 2;
}

double _desktopGridWidth(double maxWidth, EdgeInsets padding) {
  return _desktopGridAvailable(maxWidth, padding);
}
