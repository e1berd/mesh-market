import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../core/byte_size.dart';
import '../../core/models.dart';
import '../../i18n/strings.g.dart';
import '../../state/conflicts_provider.dart';
import '../../state/events_provider.dart';
import '../../state/folder_status.dart';
import '../../state/folders_provider.dart';
import '../../state/overview_problems_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/storage_provider.dart';
import '../../state/sync_progress_provider.dart';
import '../../sync/sync_event.dart';
import '../widgets/expressive.dart';
import '../widgets/folder_access_sheet.dart';
import 'overview_needs_attention.dart';
import 'overview_onboarding.dart';

part 'overview_sections.dart';
part 'overview_status_card.dart';

const _units = ['B', 'KB', 'MB', 'GB', 'TB'];

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({
    super.key,
    required this.onAddFolder,
    required this.onLinkDevice,
    required this.onShowActivity,
    required this.onSyncNow,
    required this.syncingRequested,
  });

  final VoidCallback onAddFolder;
  final VoidCallback onLinkDevice;
  final VoidCallback onShowActivity;
  final VoidCallback onSyncNow;
  final bool syncingRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peers = ref.watch(pairedPeersProvider).value ?? const [];

    if (peers.isEmpty) {
      return SafeArea(
        top: false,
        child: OverviewOnboarding(onLinkDevice: onLinkDevice),
      );
    }

    final problems = ref.watch(overviewProblemsProvider).value ?? const [];
    if (problems.isNotEmpty) {
      return SafeArea(
        top: false,
        child: OverviewNeedsAttention(problems: problems),
      );
    }

    final folders = ref.watch(foldersProvider).value ?? const <FolderConfig>[];
    final events = ref.watch(syncEventsProvider);
    final progress = ref.watch(syncProgressProvider);
    final storage = ref.watch(totalStorageProvider).value;
    final desktop = context.width >= expressiveMediumBreakpoint;
    final padding = expressiveScreenPadding(context).copyWith(top: 12);

    return SafeArea(
      top: false,
      child: ListView(
        padding: padding,
        children: [
          if (desktop)
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  flex: 13,
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      _StatusCard(
                        folders: folders.length,
                        devices: peers.length,
                        storage: storage,
                        latest: events.firstOrNull?.at,
                        syncing: progress.isNotEmpty,
                      ),
                      const SizedBox(height: 24),
                      _Folders(folders: folders),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 10,
                  child: _Recent(
                    events: events,
                    onShowActivity: onShowActivity,
                  ),
                ),
              ],
            )
          else ...[
            _StatusCard(
              folders: folders.length,
              devices: peers.length,
              storage: storage,
              latest: events.firstOrNull?.at,
              syncing: progress.isNotEmpty,
            ),
            const SizedBox(height: 14),
            _QuickActions(
              onAddFolder: onAddFolder,
              onLinkDevice: onLinkDevice,
              onSyncNow: onSyncNow,
              syncing: syncingRequested || progress.isNotEmpty,
            ),
            const SizedBox(height: 24),
            _Folders(folders: folders),
            const SizedBox(height: 24),
            _Recent(events: events, onShowActivity: onShowActivity),
          ],
        ],
      ),
    );
  }
}
