import 'package:declar_ui/declar_ui.dart';
import 'package:expressive_loading_indicator/expressive_loading_indicator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:motor/motor.dart';

import '../../core/byte_size.dart';
import '../../core/models.dart';
import '../../core/pairing.dart';
import '../../i18n/strings.g.dart';
import '../../platform/open_path.dart';
import '../../platform/storage_access.dart';
import '../../state/conflicts_provider.dart';
import '../../state/folders_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/share_controller.dart';
import '../widgets/conflict_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/expressive.dart';
import '../widgets/m3e_options_menu.dart';
import 'add_folder_screen.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desktop =
        MediaQuery.sizeOf(context).width >= expressiveMediumBreakpoint;

    return SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: expressiveScreenPadding(context).copyWith(bottom: 8),
            child: ExpressiveReveal(
              child: Row(
                children: [
                  if (desktop)
                    Text(
                      context.t.nav.folders,
                    ).size(32).weight(.w800).padding(right: 20),
                  const Spacer(),
                  M3EButton.icon(
                    onPressed: () => _add(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.t.folders.add),
                    size: .md,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ExpressiveSwitcher(child: _foldersBody(context, ref)),
          ),
        ],
      ),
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
          listPadding: expressiveListPaddingFor(context),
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

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    if (!await ensureStorageAccess()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.folders.storageDenied)),
        );
      }
      return;
    }
    final picked = await FilePicker.platform.getDirectoryPath();
    if (picked == null) return;
    final path = resolveAndroidDirectory(picked);

    if (context.mounted) context.push(AddFolderScreen(path: path));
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

  Future<void> _scan() async {
    if (mounted) setState(() => _scanning = true);
    try {
      await ref.read(foldersProvider.notifier).scan(widget.folder);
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
    final statusColor = exists
        ? colors.primaryContainer
        : colors.errorContainer;
    final statusForeground = exists
        ? colors.onPrimaryContainer
        : colors.onErrorContainer;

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
                  label: context.t.folders.scan,
                  onSelected: _scan,
                ),
                M3EMenuAction(
                  icon: Icons.group_rounded,
                  label: context.t.folders.manageAccess,
                  onSelected: () => showFolderAccessSheet(context, folder),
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
              color: scanning ? colors.secondaryContainer : statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  scanning
                      ? Icons.sync_rounded
                      : exists
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
                  size: 20,
                  color: scanning
                      ? colors.onSecondaryContainer
                      : statusForeground,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ExpressiveSwitcher(
                    child: scanning
                        ? Row(
                            key: const ValueKey('folder-scanning'),
                            mainAxisSize: .min,
                            children: [
                              const ExpressiveLoadingIndicator(
                                constraints: BoxConstraints.tightFor(
                                  width: 18,
                                  height: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(context.t.folders.scanning)
                                  .size(13)
                                  .weight(.w800)
                                  .color(colors.onSecondaryContainer),
                            ],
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
        final padding = expressiveScreenPadding(context).copyWith(top: 0);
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

void showFolderAccessSheet(BuildContext context, FolderConfig folder) {
  if (context.width >= expressiveCompactBreakpoint) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: SizedBox(
          width: 720,
          height: 700,
          child: _FolderAccessSheet(folderId: folder.id),
        ),
      ),
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: .82,
      child: _FolderAccessSheet(folderId: folder.id),
    ),
  );
}

class _FolderAccessSheet extends ConsumerWidget {
  const _FolderAccessSheet({required this.folderId});

  final String folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final folders = ref.watch(foldersProvider).value ?? const <FolderConfig>[];
    FolderConfig? match;
    for (final folder in folders) {
      if (folder.id == folderId) {
        match = folder;
        break;
      }
    }
    if (match == null) return const SizedBox.shrink();
    final current = match;

    final peers =
        ref.watch(pairedPeersProvider).value ?? const <PairingPayload>[];
    final desktop = context.width >= expressiveCompactBreakpoint;
    return SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: desktop
                  ? const EdgeInsets.fromLTRB(28, 28, 28, 16)
                  : const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    children: [
                      ExpressiveIconContainer(
                        icon: Icons.group_rounded,
                        color: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        size: 56,
                        radius: 20,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(
                              context.t.folders.accessTitle(
                                folder: current.label,
                              ),
                            ).size(24).weight(.w800),
                            const SizedBox(height: 6),
                            Text(
                              context.t.folders.accessHint,
                            ).size(14).color(colors.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (peers.isEmpty)
                    ExpressivePanel(
                      child: Text(
                        context.t.folders.noPeers,
                      ).size(14).color(colors.onSurfaceVariant).align(.center),
                    )
                  else
                    M3ECardList(
                      itemCount: peers.length,
                      itemBuilder: (_, index) =>
                          _PeerAccessTile(folder: current, peer: peers[index]),
                      outerRadius: expressiveListOuterRadius,
                      innerRadius: expressiveListInnerRadius,
                      gap: 8,
                      color: colors.surfaceContainer,
                      padding: EdgeInsets.zero,
                      margin: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: desktop
                ? const EdgeInsets.fromLTRB(28, 12, 28, 28)
                : const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.t.iceDialog.cancel),
                ),
                const SizedBox(width: 10),
                M3EButton(
                  onPressed: () => Navigator.pop(context),
                  size: .md,
                  child: Text(context.t.folders.done),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeerAccessTile extends ConsumerWidget {
  const _PeerAccessTile({required this.folder, required this.peer});

  final FolderConfig folder;
  final PairingPayload peer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAccess = folder.peerIds.contains(peer.deviceId);
    final peerConfig = folder.peer(peer.deviceId);
    final controls = _AnimatedPermissionControls(
      visible: hasAccess && peerConfig != null,
      canSend: peerConfig?.canSend ?? false,
      canReceive: peerConfig?.canReceive ?? false,
      onChanged: (selected) => ref
          .read(foldersProvider.notifier)
          .updatePeer(
            folder.id,
            peer.deviceId,
            canSend: selected.contains(0),
            canReceive: selected.contains(1),
          ),
    );
    final desktop = context.width >= expressiveCompactBreakpoint;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              ExpressiveIconContainer(
                icon: Icons.devices_rounded,
                color: hasAccess
                    ? context.colors.primaryContainer
                    : context.colors.surfaceContainerHighest,
                foregroundColor: hasAccess
                    ? context.colors.onPrimaryContainer
                    : context.colors.onSurfaceVariant,
                size: 48,
                radius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      peer.name,
                    ).size(15).weight(.w800).maxLines(1).overflow(.ellipsis),
                    const SizedBox(height: 3),
                    Text(
                          hasAccess
                              ? context.t.folders.access
                              : context.t.folders.noAccess,
                        )
                        .size(12)
                        .color(context.colors.onSurfaceVariant)
                        .maxLines(1)
                        .overflow(.ellipsis),
                  ],
                ),
              ),
              if (desktop) controls,
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Switch(
                  value: hasAccess,
                  onChanged: (granted) =>
                      _toggleAccess(ref, folder, peer, granted),
                ),
              ),
            ],
          ),
          if (!desktop) controls,
        ],
      ),
    );
  }

  void _toggleAccess(
    WidgetRef ref,
    FolderConfig folder,
    PairingPayload peer,
    bool granted,
  ) {
    if (granted) {
      ref.read(shareControllerProvider).shareWith(folder, peer);
    } else {
      ref.read(foldersProvider.notifier).removePeer(folder.id, peer.deviceId);
    }
  }
}

class _AnimatedPermissionControls extends StatefulWidget {
  const _AnimatedPermissionControls({
    required this.visible,
    required this.canSend,
    required this.canReceive,
    required this.onChanged,
  });

  final bool visible;
  final bool canSend;
  final bool canReceive;
  final ValueChanged<Set<int>> onChanged;

  @override
  State<_AnimatedPermissionControls> createState() =>
      _AnimatedPermissionControlsState();
}

class _AnimatedPermissionControlsState
    extends State<_AnimatedPermissionControls>
    with SingleTickerProviderStateMixin {
  late final SingleMotionController _motion;

  @override
  void initState() {
    super.initState();
    _motion = SingleMotionController(
      motion: M3EMotion.expressiveSpatialDefault.toMotion(),
      vsync: this,
      initialValue: widget.visible ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedPermissionControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _motion.animateTo(widget.visible ? 1 : 0);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = <int>{if (widget.canSend) 0, if (widget.canReceive) 1};
    return AnimatedBuilder(
      animation: _motion,
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: Padding(
          padding: EdgeInsets.only(
            left: context.width >= expressiveCompactBreakpoint ? 16 : 0,
            top: context.width < expressiveCompactBreakpoint ? 18 : 0,
          ),
          child: _group(context, selected),
        ),
      ),
      builder: (context, child) {
        final value = _motion.value.clamp(0.0, 1.0);
        return ClipRect(
          child: Align(
            widthFactor: value,
            heightFactor: value,
            alignment: Alignment.centerRight,
            child: Opacity(opacity: value, child: child),
          ),
        );
      },
    );
  }

  Widget _group(BuildContext context, Set<int> selected) {
    final group = M3EToggleButtonGroup(
      type: .connected,
      style: .filled,
      size: .sm,
      selectedIndices: selected,
      onSelectedIndicesChanged: widget.onChanged,
      actions: [
        M3EToggleButtonGroupAction(
          icon: const Icon(Icons.north_rounded, size: 17),
          label: Text(context.t.folders.send),
        ),
        M3EToggleButtonGroupAction(
          icon: const Icon(Icons.south_rounded, size: 17),
          label: Text(context.t.folders.receive),
        ),
      ],
    );
    return group;
  }
}
