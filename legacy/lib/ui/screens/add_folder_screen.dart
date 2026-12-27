import 'package:declar_ui/declar_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../core/folder_id.dart';
import '../../core/models.dart';
import '../../core/pairing.dart';
import '../../i18n/strings.g.dart';
import '../../platform/storage_access.dart';
import '../../state/folders_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/share_controller.dart';
import '../widgets/expressive.dart';

Future<bool?> showAddFolderFlow(BuildContext context, String path) {
  if (context.width >= expressiveMediumBreakpoint) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 720,
          height: 760,
          child: AddFolderScreen(path: path),
        ),
      ),
    );
  }
  return context.push<bool>(AddFolderScreen(path: path));
}

class _Grant {
  _Grant({this.granted = false, this.canSend = true, this.canReceive = true});
  bool granted;
  bool canSend;
  bool canReceive;
}

class AddFolderScreen extends ConsumerStatefulWidget {
  const AddFolderScreen({super.key, required this.path});

  final String path;

  @override
  ConsumerState<AddFolderScreen> createState() => _AddFolderScreenState();
}

class _AddFolderScreenState extends ConsumerState<AddFolderScreen> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _grants = <String, _Grant>{};
  late String _path = widget.path;
  bool _idTouched = false;
  bool _busy = false;
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    final label = _basename(_path);
    _name.text = label;
    _id.text = slugFolderId(label);
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      isValidFolderId(_id.text.trim()) &&
      !ref.read(foldersProvider.notifier).idTaken(_id.text.trim());

  void _onName(String value) {
    if (!_idTouched) _id.text = slugFolderId(value);
    setState(() {});
  }

  void _onId(String value) {
    _idTouched = value.trim().isNotEmpty;
    setState(() {});
  }

  Future<void> _changePath() async {
    if (!await ensureStorageAccess()) return;
    final picked = await FilePicker.platform.getDirectoryPath();
    if (picked == null) return;
    setState(() {
      _path = resolveAndroidDirectory(picked);
      if (!_idTouched && _name.text.trim().isEmpty) {
        final label = _basename(_path);
        _name.text = label;
        _id.text = slugFolderId(label);
      }
    });
  }

  Future<void> _submit() async {
    final peers = ref.read(pairedPeersProvider).value ?? const [];
    final id = _id.text.trim();
    setState(() => _busy = true);
    final outcome = await ref
        .read(foldersProvider.notifier)
        .create(
          path: _path,
          label: _name.text.trim(),
          folderId: id,
          peers: [
            for (final peer in peers)
              if (_grants[peer.deviceId]?.granted ?? false)
                FolderPeer(
                  deviceId: peer.deviceId,
                  canSend: _grants[peer.deviceId]!.canSend,
                  canReceive: _grants[peer.deviceId]!.canReceive,
                ),
          ],
        );
    if (!mounted) return;
    if (outcome != AddFolderOutcome.added) {
      setState(() => _busy = false);
      final t = context.t;
      context.showSnackBar(
        outcome == AddFolderOutcome.idTaken
            ? t.addFolder.idTaken
            : t.addFolder.pathTaken,
      );
      return;
    }
    final folder = (ref.read(foldersProvider).value ?? const []).firstWhere(
      (f) => f.id == id,
    );
    final share = ref.read(shareControllerProvider);
    for (final peer in peers) {
      if (_grants[peer.deviceId]?.granted ?? false) {
        await share.shareWith(folder, peer);
      }
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    return Scaffold()
        .appBar(
          AppBar(
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.close_rounded),
            ),
            title: Text(t.addFolder.title).weight(.w800),
          ),
        )
        .body(
          SafeArea(
            top: false,
            child: ExpressiveResponsiveCenter(
              maxWidth: 680,
              child: ExpressiveReveal(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: .stretch,
                          children: [
                            _stepTitle(context, 1, t.addFolder.folderStep),
                            const SizedBox(height: 10),
                            _pathChip(context),
                            const SizedBox(height: 10),
                            _nameField(context),
                            const SizedBox(height: 22),
                            _stepTitle(context, 2, t.addFolder.devicesStep),
                            Text(t.addFolder.accessRequiredHint)
                                .size(13)
                                .color(context.colors.onSurfaceVariant)
                                .padding(left: 6, top: 6, bottom: 10),
                            _accessSection(context, peers),
                            const SizedBox(height: 14),
                            _advancedPanel(context),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    M3EButton(
                      onPressed: _submit,
                      enabled: _valid && !_busy,
                      size: .md,
                      child: Text(t.addFolder.createAndSync),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }

  Widget _pathChip(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(Icons.folder_rounded, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _shortPath(_path),
            ).size(14).weight(.w600).maxLines(1).overflow(.ellipsis),
          ),
          M3EButton(
            onPressed: _busy ? null : _changePath,
            style: .tonal,
            size: .sm,
            child: Text(context.t.addFolder.change),
          ),
        ],
      ),
    );
  }

  Widget _nameField(BuildContext context) {
    final t = context.t;
    return Material(
      color: context.colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: TextField(
          controller: _name,
          autofocus: true,
          onChanged: _onName,
          decoration: InputDecoration(
            labelText: t.addFolder.nameLabel,
            hintText: t.addFolder.nameHint,
          ),
        ),
      ),
    );
  }

  Widget _advancedPanel(BuildContext context) {
    final t = context.t;
    final id = _id.text.trim();
    final showTaken =
        id.isNotEmpty && ref.read(foldersProvider.notifier).idTaken(id);
    return Material(
      color: context.colors.surfaceContainer,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            onTap: () => setState(() => _advanced = !_advanced),
            leading: const Icon(Icons.tune_rounded),
            title: Text(t.addFolder.advanced).weight(.w800),
            subtitle: Text(t.addFolder.advancedHint),
            trailing: Icon(
              _advanced ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            ),
          ),
          if (_advanced)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _id,
                onChanged: _onId,
                decoration: InputDecoration(
                  labelText: t.addFolder.idLabel,
                  hintText: t.addFolder.idHint,
                  errorText: showTaken ? t.addFolder.idTaken : null,
                  suffixIcon: IconButton(
                    tooltip: t.addFolder.idInfo,
                    icon: const Icon(Icons.info_outline_rounded),
                    onPressed: () => _showInfo(context),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _accessSection(BuildContext context, List<PairingPayload> peers) {
    final t = context.t;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        if (peers.isEmpty)
          Text(
            t.addFolder.noPeers,
          ).size(14).color(colors.onSurfaceVariant).padding(vertical: 8)
        else
          M3ECardList(
            itemCount: peers.length,
            itemBuilder: (context, index) => _peerTile(context, peers[index]),
            outerRadius: expressiveListOuterRadius,
            innerRadius: expressiveListInnerRadius,
            gap: expressiveListGap,
            color: colors.surfaceContainerHigh,
            padding: expressiveListPadding,
            margin: EdgeInsets.zero,
          ),
      ],
    );
  }

  Widget _stepTitle(BuildContext context, int step, String label) => Row(
    children: [
      Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.primary,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$step',
        ).size(12).weight(.w800).color(context.colors.onPrimary),
      ),
      const SizedBox(width: 10),
      Text(
        label,
      ).size(12).weight(.w800).letterSpacing(.3).color(context.colors.primary),
    ],
  ).padding(left: 6);

  Widget _peerTile(BuildContext context, PairingPayload peer) {
    final t = context.t;
    final colors = context.colors;
    final grant = _grants.putIfAbsent(peer.deviceId, _Grant.new);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            ExpressiveIconContainer(
              icon: Icons.devices_rounded,
              color: grant.granted
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              foregroundColor: grant.granted
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
              size: 44,
              radius: 14,
            ).padding(right: 14),
            Expanded(child: Text(peer.name).size(15).weight(.w700)),
            Switch(
              value: grant.granted,
              onChanged: (v) => setState(() => grant.granted = v),
            ),
          ],
        ),
        if (grant.granted) ...[
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(t.addFolder.send).size(13).weight(.w500),
            value: grant.canSend,
            onChanged: (v) => setState(() => grant.canSend = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(t.addFolder.receive).size(13).weight(.w500),
            value: grant.canReceive,
            onChanged: (v) => setState(() => grant.canReceive = v),
          ),
        ],
      ],
    );
  }

  void _showInfo(BuildContext context) {
    final t = context.t;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.addFolder.idInfoTitle),
        content: Text(t.addFolder.idInfoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.addFolder.gotIt),
          ),
        ],
      ),
    );
  }
}

String _basename(String path) {
  final parts = path.split(RegExp(r'[/\\]'))..removeWhere((p) => p.isEmpty);
  return parts.isEmpty ? path : parts.last;
}

String _shortPath(String path) {
  final parts = path.split(RegExp(r'[/\\]'))..removeWhere((p) => p.isEmpty);
  if (parts.length <= 2) return path;
  return '…/${parts[parts.length - 2]}/${parts.last}';
}
