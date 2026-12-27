import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';

import '../../i18n/strings.g.dart';
import '../../state/folders_provider.dart';
import '../../state/identity_provider.dart';
import '../../state/overview_problems_provider.dart';
import '../../state/peers_provider.dart';
import '../../state/sync_progress_provider.dart';
import '../../sync/sync_event.dart';
import '../widgets/conflict_sheet.dart';
import '../widgets/expressive.dart';
import '../widgets/folder_access_sheet.dart';
import '../widgets/grant_access_sheet.dart';
import '../widgets/transaction_row.dart';

class OverviewNeedsAttention extends ConsumerWidget {
  const OverviewNeedsAttention({super.key, required this.problems});

  final List<FolderProblem> problems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final t = context.t.overview;
    final progress = ref.watch(syncProgressProvider).values.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final padding = expressiveScreenPadding(context).copyWith(top: 12);

    return ListView(
      padding: padding,
      children: [
        ExpressiveReveal(
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  crossAxisAlignment: .stretch,
                  spacing: 10,
                  children: [
                    Row(
                      children: [
                        ExpressiveIconContainer(
                          icon: Icons.error_rounded,
                          color: colors.error,
                          foregroundColor: colors.onError,
                          size: 56,
                          radius: 20,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(t.status.toUpperCase()).size(11).weight(
                                .w800,
                              ).letterSpacing(.4).color(
                                colors.onErrorContainer.withValues(alpha: .75),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.problemsHeadline(n: problems.length),
                              ).size(24).weight(.w800).color(
                                colors.onErrorContainer,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      t.problemsBody(n: problems.length),
                    ).size(13.5).color(colors.onErrorContainer.withValues(alpha: .9)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: Text(t.needsAction)
                        .size(11.5)
                        .weight(.w800)
                        .letterSpacing(.3)
                        .color(colors.error),
                  ),
                  for (final problem in problems) _ProblemCard(problem: problem),
                ],
              ),
              if (progress.isNotEmpty)
                _InProgressCard(progress: progress.first),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.problem});

  final FolderProblem problem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.overview;
    final folder = problem.folder;

    final (icon, roleColor, roleContainer, onRoleContainer, title, body, actionLabel, actionIcon) =
        switch (problem.kind) {
          ProblemKind.missingAccess => (
            Icons.folder_off_rounded,
            colors.error,
            colors.errorContainer,
            colors.onErrorContainer,
            t.problemMissingAccessTitle,
            t.problemMissingAccessBody(folder: folder.label),
            t.grantAccess,
            Icons.lock_open_rounded,
          ),
          ProblemKind.unshared => (
            Icons.person_off_rounded,
            colors.tertiary,
            colors.tertiaryContainer,
            colors.onTertiaryContainer,
            t.problemUnsharedTitle,
            t.problemUnsharedBody(folder: folder.label),
            context.t.folders.chooseDevices,
            Icons.group_add_rounded,
          ),
          ProblemKind.conflict => (
            Icons.warning_amber_rounded,
            colors.error,
            colors.errorContainer,
            colors.onErrorContainer,
            t.problemConflictTitle,
            t.problemConflictBody(folder: folder.label),
            context.t.activity.actionResolve,
            Icons.merge_type_rounded,
          ),
        };

    void onAction() {
      switch (problem.kind) {
        case ProblemKind.missingAccess:
          showGrantAccessSheet(context, folder);
        case ProblemKind.unshared:
          showFolderAccessSheet(context, folder);
        case ProblemKind.conflict:
          showConflictSheet(context, folder.id);
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: roleColor),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              ExpressiveIconContainer(
                icon: icon,
                color: roleContainer,
                foregroundColor: onRoleContainer,
                size: 48,
                radius: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(title).size(15).weight(.w800),
                    const SizedBox(height: 3),
                    Text(body).size(13).color(colors.onSurfaceVariant),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              M3EButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon, size: 18),
                label: Text(actionLabel),
                decoration: M3EButtonDecoration.styleFrom(
                  backgroundColor: roleColor,
                  foregroundColor: colors.surface,
                ),
                size: .sm,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InProgressCard extends ConsumerWidget {
  const _InProgressCard({required this.progress});

  final SyncProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final peers = ref.watch(pairedPeersProvider).value ?? const [];
    final names = {for (final peer in peers) peer.deviceId: peer.name};
    final folders = ref.watch(foldersProvider).value ?? const [];
    final labels = {for (final folder in folders) folder.id: folder.label};
    final you = ref.watch(deviceNameProvider).value ?? context.t.activity.you;

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Text(context.t.activity.liveTitle.toUpperCase())
              .size(11.5)
              .weight(.w800)
              .letterSpacing(.3)
              .color(colors.primary),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TransactionRow(
            progress: progress,
            peerName: names[progress.peerId] ?? progress.peerId,
            folderLabel: labels[progress.folderId] ?? progress.folderId,
            you: you,
          ),
        ),
      ],
    );
  }
}
