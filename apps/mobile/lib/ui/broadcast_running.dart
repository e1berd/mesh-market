import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'tint.dart';
import 'widgets/broadcast_waves.dart';
import 'widgets/code_card.dart';
import 'widgets/file_list.dart';
import 'widgets/modifiers.dart';
import 'widgets/perpetual.dart';
import 'widgets/springs.dart';

const _tall = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 56)));

class RunningBroadcast extends ConsumerWidget {
  const RunningBroadcast({super.key, required this.broadcast});

  final Broadcast broadcast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final code = broadcast.code;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ListView(
          padding: const .fromLTRB(16, 4, 16, 16),
          children: [
            _Heading(isReady: code != null).padding(horizontal: 8, bottom: 4),
            BroadcastWaves(
              child: CodeCard(code: code, semanticsLabel: 'Код раздачи'),
            ).maxWidth(420).centered(),
            Row(
              spacing: 8,
              children: [
                _Counter(
                  value: broadcast.downloads,
                  label: 'скачали',
                  tint: colors.tint(.outgoing),
                ).expanded(),
                _Counter(
                  value: broadcast.active,
                  label: 'качают сейчас',
                  tint: colors.tint(.incoming),
                ).expanded(),
              ],
            ).padding(vertical: 12),
            Text(
              '${formatFiles(broadcast.fileNames.length)}, '
              '${formatBytes(broadcast.totalBytes)}',
              style: context.type.titleMediumEmphasized,
            ).padding(horizontal: 8, bottom: 8),
            FileList(names: broadcast.fileNames),
          ],
        ).expanded(),
        Row(
          spacing: 8,
          children: [
            FilledButton.tonal(
              style: _tall,
              onPressed: () => ref.run((node) => node.stopBroadcast()),
              child: const Text('Остановить'),
            ).expanded(),
            FilledButton.icon(
              style: _tall,
              onPressed: code == null ? null : () => ref.share(code),
              icon: const Icon(Icons.share_rounded),
              label: const Text('Поделиться'),
            ).expanded(),
          ],
        ).padding(horizontal: 16, top: 12, bottom: 16),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.isReady});

  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      spacing: 16,
      children: [
        Perpetual(
          period: const Duration(seconds: 14),
          builder: (_, phase, child) => Stack(
            alignment: .center,
            children: [
              RotationTransition(turns: phase, child: child),
              Icon(Icons.cast_rounded, size: 28, color: colors.onPrimary),
            ],
          ),
          child: const SizedBox.square(dimension: 64).background(
            colors.primary,
            shape: MaterialShapeBorder(shape: MaterialShapes.sunny),
          ),
        ),
        Column(
          crossAxisAlignment: .start,
          children: [
            Text('Раздаём всем', style: context.type.headlineLargeEmphasized),
            Text(
              isReady ? 'Идёт, пока открыт Hopline' : 'Готовим код',
              style: context.type.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ).expanded(),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.value,
    required this.label,
    required this.tint,
  });

  final int value;
  final String label;
  final Tint tint;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child:
        Column(
              crossAxisAlignment: .start,
              children: [
                SpringIn(
                  key: ValueKey(value),
                  child: Text(
                    '$value',
                    style: context.type.displaySmallEmphasized?.copyWith(
                      color: tint.onContainer,
                    ),
                  ),
                ),
                Text(
                  label,
                  style: context.type.labelLargeEmphasized?.copyWith(
                    color: tint.onContainer,
                  ),
                ),
              ],
            )
            .padding(horizontal: 20, vertical: 16)
            .background(
              tint.container,
              shape: const RoundedRectangleBorder(
                borderRadius: .all(.circular(28)),
              ),
            ),
  );
}
