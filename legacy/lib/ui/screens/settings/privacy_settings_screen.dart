import 'package:declar_ui/declar_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../../core/models.dart';
import '../../../i18n/strings.g.dart';
import '../../../state/folders_provider.dart';
import '../../../state/identity_provider.dart';
import '../../../state/overview_problems_provider.dart';
import '../../widgets/expressive.dart';
import '../../widgets/grant_access_sheet.dart';
import 'settings_page_scaffold.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final t = context.t.settings;
    final folders = ref.watch(foldersProvider).value ?? const <FolderConfig>[];
    final problems = ref.watch(overviewProblemsProvider).value ?? const [];
    final missing = problems
        .where((p) => p.kind == ProblemKind.missingAccess)
        .length;
    final identity = ref.watch(identityProvider).value;

    return SettingsPageScaffold(
      title: t.privacy,
      embedded: embedded,
      children: [
        if (missing > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Icon(Icons.error_rounded, color: colors.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.privacyBanner(n: missing),
                  ).size(14).weight(.w800).color(colors.onErrorContainer),
                ),
              ],
            ),
          ),
        if (folders.isNotEmpty)
          ExpressiveSection(
            title: t.privacyPermissionsTitle,
            children: [
              for (final folder in folders)
                _FolderPermissionRow(folder: folder),
            ],
          ),
        if (defaultTargetPlatform == TargetPlatform.android)
          _AndroidAccessNote(message: t.privacyAndroidScopeHint),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 640;
            final cards = [
              _InfoCard(
                icon: Icons.enhanced_encryption_rounded,
                title: t.privacyEncryptionTitle,
                child: Text(
                  t.privacyEncryptionBody,
                ).size(13).color(colors.onSurfaceVariant),
              ),
              _InfoCard(
                icon: Icons.vpn_key_rounded,
                title: t.privacyKeyTitle,
                child: _DeviceKey(deviceId: identity?.id),
              ),
            ];
            if (compact) {
              return Column(
                crossAxisAlignment: .stretch,
                spacing: 12,
                children: cards,
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: .stretch,
                spacing: 12,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AndroidAccessNote extends StatelessWidget {
  const _AndroidAccessNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Icon(Icons.info_outline_rounded, color: colors.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message).size(13).color(colors.onSecondaryContainer),
          ),
        ],
      ),
    );
  }
}

class _FolderPermissionRow extends ConsumerWidget {
  const _FolderPermissionRow({required this.folder});

  final FolderConfig folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final t = context.t.settings;
    final exists =
        ref.watch(folderExistsProvider(folder.localPath)).value ?? false;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: exists ? null : () => showGrantAccessSheet(context, folder),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ExpressiveIconContainer(
                icon: exists ? Icons.folder_rounded : Icons.folder_off_rounded,
                color: exists ? colors.primaryContainer : colors.errorContainer,
                foregroundColor: exists
                    ? colors.onPrimaryContainer
                    : colors.onErrorContainer,
                size: 44,
                radius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  folder.label,
                ).size(15).weight(.w800).maxLines(1).overflow(.ellipsis),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: exists
                      ? colors.primaryContainer
                      : colors.errorContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Icon(
                      exists ? Icons.check_circle_rounded : Icons.error_rounded,
                      size: 15,
                      color: exists
                          ? colors.onPrimaryContainer
                          : colors.onErrorContainer,
                    ),
                    const SizedBox(width: 6),
                    Text(exists ? t.privacyGranted : t.privacyNeeded)
                        .size(12)
                        .weight(.w800)
                        .color(
                          exists
                              ? colors.onPrimaryContainer
                              : colors.onErrorContainer,
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(title).size(14.5).weight(.w800)),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

class _DeviceKey extends StatelessWidget {
  const _DeviceKey({required this.deviceId});

  final String? deviceId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.settings;
    final id = deviceId ?? '…';
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 10,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            id,
            style: const TextStyle(fontFamily: 'monospace'),
          ).size(12.5).color(colors.onSurface),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: M3EButton.icon(
            onPressed: deviceId == null
                ? null
                : () {
                    Clipboard.setData(ClipboardData(text: deviceId!));
                    context.showSnackBar(t.privacyKeyCopied);
                  },
            icon: const Icon(Icons.copy_rounded),
            label: Text(t.privacyCopyKey),
            style: .tonal,
            size: .sm,
          ),
        ),
      ],
    );
  }
}
