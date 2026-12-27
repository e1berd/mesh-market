import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'widgets/modifiers.dart';
import 'widgets/shape_badge.dart';
import 'widgets/springs.dart';

class Incoming extends ConsumerWidget {
  const Incoming({super.key, required this.snapshot});

  final Snapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      for (final request in snapshot.pairRequests)
        _IncomingCard(
          key: ValueKey('pair-${request.deviceId}'),
          icon: Icons.add_link_rounded,
          title: '${request.name} хочет подключиться',
          detail: 'Сверьте код на обоих экранах',
          code: request.code,
          acceptLabel: 'Совпадает',
          declineLabel: 'Нет',
          onAccept: () => ref.pair(request.deviceId),
          onDecline: () => ref.run(
            (node) => node.declinePairing(deviceId: request.deviceId),
          ),
        ),
      for (final invite in snapshot.invites)
        _IncomingCard(
          key: ValueKey('invite-${invite.id}'),
          icon: Icons.south_rounded,
          title: invite.fileNames.isEmpty
              ? 'Входящие файлы'
              : formatTitle(invite.fileNames),
          detail:
              '${invite.sender} · ${formatFiles(invite.fileCount)}'
              ' · ${formatBytes(invite.totalBytes)}',
          acceptLabel: 'Принять',
          declineLabel: 'Отклонить',
          onAccept: () =>
              ref.run((node) => node.acceptInvite(inviteId: invite.id)),
          onDecline: () =>
              ref.run((node) => node.declineInvite(inviteId: invite.id)),
        ),
    ],
  );
}

class _IncomingCard extends StatelessWidget {
  const _IncomingCard({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.acceptLabel,
    required this.declineLabel,
    required this.onAccept,
    required this.onDecline,
    this.code,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String? code;
  final String acceptLabel;
  final String declineLabel;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SpringIn(
      child:
          Column(
                crossAxisAlignment: .stretch,
                spacing: 16,
                children: [
                  Row(
                    spacing: 16,
                    children: [
                      ShapeBadge(
                        icon: icon,
                        shape: MaterialShapeBorder(
                          shape: MaterialShapes.cookie9Sided,
                        ),
                        color: colors.tertiary,
                        onColor: colors.onTertiary,
                      ),
                      Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            title,
                            style: _onContainer(
                              context.type.titleLargeEmphasized,
                              colors,
                            ),
                          ),
                          Text(
                            detail,
                            style: _onContainer(
                              context.type.bodyMedium,
                              colors,
                            ),
                          ),
                        ],
                      ).expanded(),
                    ],
                  ),
                  if (code case final code?)
                    Text(
                      code,
                      textAlign: .center,
                      style: _onContainer(
                        context.type.headlineSmallEmphasized,
                        colors,
                      ),
                    ),
                  Row(
                    spacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: onDecline,
                        child: Text(declineLabel),
                      ).expanded(),
                      FilledButton(
                        onPressed: onAccept,
                        child: Text(acceptLabel),
                      ).expanded(),
                    ],
                  ),
                ],
              )
              .padding(all: 20)
              .background(
                colors.tertiaryContainer,
                shape: const RoundedRectangleBorder(
                  borderRadius: .all(.circular(36)),
                ),
              ),
    ).padding(bottom: 16);
  }

  TextStyle? _onContainer(TextStyle? style, ColorScheme colors) =>
      style?.copyWith(color: colors.onTertiaryContainer);
}
