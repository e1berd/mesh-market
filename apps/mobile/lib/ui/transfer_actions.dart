import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'tint.dart';
import 'widgets/modifiers.dart';

const _tall = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 56)));

class TransferActions extends ConsumerWidget {
  const TransferActions({super.key, required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!transfer.isFinished) {
      return FilledButton.tonal(
        style: _tall,
        onPressed: () =>
            ref.run((node) => node.cancelTransfer(transferId: transfer.id)),
        child: const Text('Отменить'),
      );
    }
    final (:label, :icon, :action) = _primary(ref);
    final quiet = _tall.copyWith(
      backgroundColor: WidgetStatePropertyAll(context.colors.surfaceBright),
      foregroundColor: WidgetStatePropertyAll(context.colors.onSurface),
    );
    return Row(
      spacing: 8,
      children: [
        FilledButton(
          style: quiet,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Готово'),
        ).expanded(),
        if (action != null)
          FilledButton.icon(
            style: tintedButton(context.colors.tint(transfer.direction))
                .merge(_tall),
            onPressed: action,
            icon: Icon(icon),
            label: Text(label),
          ).expanded(),
      ],
    );
  }

  ({String label, IconData icon, VoidCallback? action}) _primary(
    WidgetRef ref,
  ) {
    final peerId = transfer.peerId;
    return switch (transfer) {
      Transfer(isText: true, :final text) => (
        label: 'Скопировать',
        icon: Icons.copy_rounded,
        action: text == null ? null : () => ref.copy(text),
      ),
      Transfer(direction: .incoming, :final savedPaths) => (
        label: 'Открыть папку',
        icon: Icons.folder_open_rounded,
        action: savedPaths.isEmpty
            ? null
            : () => ref.openFolder(savedPaths.first),
      ),
      _ => (
        label: 'Отправить ещё',
        icon: Icons.north_rounded,
        action: peerId == null ? null : () => ref.pickAndSend(peerId),
      ),
    };
  }
}
