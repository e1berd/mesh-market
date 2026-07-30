import 'package:declar_ui/declar_ui.dart';

import '../../../i18n/strings.g.dart';
import 'settings_page_scaffold.dart';
import 'widgets/always_sync_card.dart';
import 'widgets/background_sync_row.dart';
import 'widgets/schedule_group_card.dart';

class SyncSettingsScreen extends StatelessWidget {
  const SyncSettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return SettingsPageScaffold(
      title: context.t.settings.syncTitle,
      embedded: embedded,
      children: const [
        AlwaysSyncCard(),
        ScheduleGroupCard(),
        BackgroundSyncRow(),
      ],
    );
  }
}
