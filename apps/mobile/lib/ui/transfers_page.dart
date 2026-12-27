import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'tint.dart';
import 'transfer_tab.dart';
import 'widgets/message_state.dart';
import 'widgets/shape_badge.dart';
import 'widgets/springs.dart';
import 'widgets/tile_group.dart';
import 'widgets/underline_tabs.dart';

const _listTravel = 48.0;
const _tabs = <(TransferDirection, String)>[
  (.outgoing, 'Отправленные'),
  (.incoming, 'Полученные'),
];

class TransfersPage extends ConsumerStatefulWidget {
  const TransfersPage({super.key, required this.snapshot});

  final Snapshot snapshot;

  @override
  ConsumerState<TransfersPage> createState() => _TransfersPageState();
}

class _TransfersPageState extends ConsumerState<TransfersPage> {
  final _search = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(transferTabProvider);
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        UnderlineTabs(
          labels: [for (final (_, label) in _tabs) label],
          selected: _tabs.indexWhere((it) => it.$1 == tab),
          onSelect: (index) =>
              ref.read(transferTabProvider.notifier).show(_tabs[index].$1),
          trailing: IconButton(
            tooltip: _isSearching ? 'Закрыть поиск' : 'Поиск по файлам',
            onPressed: _toggleSearch,
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
          ),
        ),
        if (_isSearching)
          SpringIn(
            child: TextField(
              controller: _search,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Поиск по файлам',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
        SlideIn(
          key: ValueKey(tab),
          from: tab == .outgoing ? -_listTravel : _listTravel,
          child: _list(tab),
        ),
      ],
    );
  }

  Widget _list(TransferDirection tab) {
    final query = _search.text.trim().toLowerCase();
    final broadcast = tab == .outgoing ? widget.snapshot.broadcast : null;
    final tiles = [
      if (broadcast != null &&
          broadcast.fileNames.any((it) => it.toLowerCase().contains(query)))
        _broadcastTile(broadcast),
      for (final transfer in widget.snapshot.transfers)
        if (transfer.direction == tab &&
            (query.isEmpty || transfer.contains(query)))
          _transferTile(transfer),
    ];
    if (tiles.isNotEmpty) return TileGroup(tiles: tiles);
    return switch (tab) {
      _ when query.isNotEmpty => const MessageState(
        icon: Icons.search_off_rounded,
        title: 'Ничего не найдено',
        detail: 'Проверьте название файла',
      ),
      .outgoing => const MessageState(
        icon: Icons.north_rounded,
        title: 'Вы ещё ничего не отправляли',
        detail: 'Выберите устройство и отправьте на него файл',
      ),
      .incoming => const MessageState(
        icon: Icons.south_rounded,
        title: 'Здесь появятся полученные файлы',
        detail: 'Файлы с других устройств и загрузки по коду',
      ),
    };
  }

  Tile _broadcastTile(Broadcast broadcast) => Tile(
    key: const ValueKey('broadcast'),
    leading: ShapeBadge(
      icon: Icons.cast_rounded,
      shape: MaterialShapeBorder(shape: MaterialShapes.sunny),
      color: context.colors.primary,
      onColor: context.colors.onPrimary,
    ),
    title: formatTitle(broadcast.fileNames),
    detail: 'Все по коду · ${broadcast.status}',
    onTap: ref.openBroadcast,
    trailing: IconButton(
      tooltip: 'Остановить раздачу',
      onPressed: () => ref.run((node) => node.stopBroadcast()),
      icon: const Icon(Icons.close_rounded),
    ),
  );

  Tile _transferTile(Transfer transfer) => Tile(
    key: ValueKey(transfer.id),
    leading: _TransferBadge(transfer: transfer),
    title: transfer.title,
    onTap: () => ref.showTransfer(transfer.id),
    detail: '${transfer.peerName} · ${transfer.status}',
    trailing: transfer.isFinished
        ? _copyButton(transfer, ref)
        : IconButton(
            tooltip: 'Отменить',
            onPressed: () =>
                ref.run((node) => node.cancelTransfer(transferId: transfer.id)),
            icon: const Icon(Icons.close_rounded),
          ),
    footer: transfer.state == .transferring
        ? _TransferProgress(transfer: transfer)
        : null,
  );

  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    if (!_isSearching) _search.clear();
  });
}

Widget? _copyButton(Transfer transfer, WidgetRef ref) =>
    switch (transfer.text) {
      final text? => IconButton(
        tooltip: 'Скопировать текст',
        onPressed: () => ref.copy(text),
        icon: const Icon(Icons.copy_rounded),
      ),
      null => null,
    };

class _TransferBadge extends StatelessWidget {
  const _TransferBadge({required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = colors.tint(transfer.direction);
    final (icon, shape, color, onColor) = switch (transfer.state) {
      .completed => (
        Icons.check_rounded,
        MaterialShapes.sunny,
        tint.strong,
        tint.onStrong,
      ),
      .failed || .declined || .expired || .cancelled => (
        Icons.close_rounded,
        MaterialShapes.circle,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      _ => (
        transfer.direction == .incoming
            ? Icons.south_rounded
            : Icons.north_rounded,
        MaterialShapes.cookie6Sided,
        tint.container,
        tint.onContainer,
      ),
    };
    return ShapeBadge(
      icon: icon,
      shape: MaterialShapeBorder(shape: shape),
      color: color,
      onColor: onColor,
    );
  }
}

class _TransferProgress extends StatelessWidget {
  const _TransferProgress({required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context) => SingleMotionBuilder(
    value: transfer.progress,
    motion: context.spatialSpring,
    builder: (_, value, _) => LinearProgressIndicator(
      value: value.clamp(0, 1),
      color: context.colors.tint(transfer.direction).strong,
      minHeight: 10,
      borderRadius: .circular(5),
      semanticsLabel: 'Ход передачи',
    ),
  );
}
