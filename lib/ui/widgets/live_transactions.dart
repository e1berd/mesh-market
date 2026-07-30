import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../i18n/strings.g.dart';
import '../../state/folders_provider.dart';
import '../../state/identity_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/sync_progress_provider.dart';
import 'expressive.dart';
import 'transaction_row.dart';

const _liveMaxWidth = 940.0;

class LiveTransactions extends ConsumerWidget {
  const LiveTransactions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(syncProgressProvider);
    if (progress.isEmpty) return const SizedBox.shrink();

    final entries = progress.values.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    final names = {for (final peer in peers) peer.deviceId: peer.name};
    final folders = ref.watch(foldersProvider).value ?? const [];
    final labels = {for (final folder in folders) folder.id: folder.label};
    final you = ref.watch(deviceNameProvider).value ?? context.t.activity.you;

    return Padding(
      padding: expressiveScreenPadding(context).copyWith(top: 0, bottom: 12),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _liveMaxWidth),
          child: ExpressiveSection(
            title: context.t.activity.liveTitle,
            children: [
              for (final entry in entries)
                TransactionRow(
                  progress: entry,
                  peerName: names[entry.peerId] ?? entry.peerId,
                  folderLabel: labels[entry.folderId] ?? entry.folderId,
                  you: you,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
