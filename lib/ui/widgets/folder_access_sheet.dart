import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:motor/motor.dart';

import '../../core/models.dart';
import '../../core/pairing.dart';
import '../../i18n/strings.g.dart';
import '../../state/folders_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/share_controller.dart';
import 'expressive.dart';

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
