part of 'overview_screen.dart';

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.folders,
    required this.devices,
    required this.storage,
    required this.latest,
    required this.syncing,
  });

  final int folders;
  final int devices;
  final int? storage;
  final DateTime? latest;
  final bool syncing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.overview;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(32),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final icon = ExpressiveIconContainer(
            icon: syncing ? Icons.sync_rounded : Icons.cloud_done_rounded,
            color: colors.primary,
            foregroundColor: colors.onPrimary,
            size: 72,
            radius: 24,
          );
          final details = Column(
            crossAxisAlignment: .start,
            children: [
              Text(t.status)
                  .size(12)
                  .weight(.w800)
                  .color(colors.onPrimaryContainer.withValues(alpha: .76)),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  syncing ? t.syncing : t.allSynced,
                  softWrap: false,
                ).size(30).weight(.w800).color(colors.onPrimaryContainer),
              ),
              if (latest != null) ...[
                const SizedBox(height: 5),
                Text(t.latestChange(time: _time(latest!)))
                    .size(13)
                    .color(colors.onPrimaryContainer.withValues(alpha: .8)),
              ],
            ],
          );
          final pills = [
            _Pill(Icons.folder_rounded, t.folders(count: folders)),
            _Pill(Icons.devices_rounded, t.devices(count: devices)),
            _Pill(
              Icons.sd_storage_rounded,
              t.storage(
                size: storage == null ? '…' : formatBytes(storage!, _units),
              ),
            ),
          ];
          if (constraints.maxWidth >= 620) {
            return Row(
              children: [
                icon,
                const SizedBox(width: 20),
                Expanded(child: details),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: .end,
                  children: [
                    for (final pill in pills) ...[
                      pill,
                      if (pill != pills.last) const SizedBox(height: 8),
                    ],
                  ],
                ),
              ],
            );
          }
          return Wrap(
            spacing: 20,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              icon,
              SizedBox(width: 300, child: details),
              Wrap(spacing: 8, runSpacing: 8, children: pills),
            ],
          );
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: colors.onPrimaryContainer.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(icon, size: 16, color: colors.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(label).size(12).weight(.w800).color(colors.onPrimaryContainer),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onAddFolder,
    required this.onLinkDevice,
    required this.onSyncNow,
    required this.syncing,
  });
  final VoidCallback onAddFolder;
  final VoidCallback onLinkDevice;
  final VoidCallback onSyncNow;
  final bool syncing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _Action(
          Icons.create_new_folder_rounded,
          context.t.overview.addFolder,
          onAddFolder,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _Action(
          Icons.add_link_rounded,
          context.t.overview.linkDevice,
          onLinkDevice,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _Action(
          Icons.sync_rounded,
          context.t.overview.syncNow,
          onSyncNow,
          busy: syncing,
        ),
      ),
    ],
  );
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap, {this.busy = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .center,
            children: [
              ExpressiveSwitcher(
                alignment: Alignment.centerLeft,
                child: busy
                    ? SizedBox(
                        key: const ValueKey('busy'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : Icon(
                        icon,
                        key: const ValueKey('idle'),
                        color: colors.primary,
                        size: 25,
                      ),
              ),
              const SizedBox(height: 10),
              Text(label).size(13).weight(.w800),
            ],
          ),
        ),
      ),
    );
  }
}
