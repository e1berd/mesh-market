import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'widgets/message_state.dart';
import 'widgets/shape_badge.dart';
import 'widgets/springs.dart';
import 'widgets/tile_group.dart';

class TransfersPage extends ConsumerWidget {
  const TransfersPage({super.key, required this.transfers});

  final List<Transfer> transfers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (transfers.isEmpty) {
      return const MessageState(
        icon: Icons.swap_vert_rounded,
        title: 'Здесь появятся передачи',
        detail: 'Отправьте файл на одно из своих устройств',
      );
    }
    return TileGroup(
      tiles: [
        for (final transfer in transfers)
          Tile(
            key: ValueKey(transfer.id),
            leading: _TransferBadge(transfer: transfer),
            title: transfer.title,
            onTap: () => ref.showTransfer(transfer.id),
            detail: '${transfer.peer} · ${transfer.status}',
            trailing: transfer.isFinished
                ? _copyButton(transfer, ref)
                : IconButton(
                    tooltip: 'Отменить',
                    onPressed: () => ref.run(
                      (node) => node.cancelTransfer(transferId: transfer.id),
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
            footer: transfer.state == .transferring
                ? _TransferProgress(value: transfer.progress)
                : null,
          ),
      ],
    );
  }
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
    final (icon, shape, color, onColor) = switch (transfer.state) {
      .completed => (
        Icons.check_rounded,
        MaterialShapes.sunny,
        colors.primary,
        colors.onPrimary,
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
        colors.secondaryContainer,
        colors.onSecondaryContainer,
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
  const _TransferProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => SingleMotionBuilder(
    value: value,
    motion: context.spatialSpring,
    builder: (_, value, _) => LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: 10,
      borderRadius: .circular(5),
      semanticsLabel: 'Ход передачи',
    ),
  );
}
