import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import '../node/providers.dart';
import 'actions.dart';
import 'devices_page.dart';
import 'format.dart';
import 'tint.dart';
import 'widgets/file_list.dart';
import 'widgets/modifiers.dart';
import 'widgets/springs.dart';

Color _ink(BuildContext context, Transfer transfer) =>
    transfer.state == .completed
    ? context.colors.tint(transfer.direction).onContainer
    : context.colors.onSurface;

Color _softInk(BuildContext context, Transfer transfer) =>
    transfer.state == .completed
    ? context.colors.tint(transfer.direction).onContainer
    : context.colors.onSurfaceVariant;

class TransferHeading extends ConsumerWidget {
  const TransferHeading({super.key, required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(snapshotProvider).value?.devices ?? const [];
    final kind = devices
        .where((device) => device.id == transfer.peerId)
        .map((device) => device.kind)
        .firstOrNull;
    final soft = _softInk(context, transfer);
    return Column(
      crossAxisAlignment: .start,
      spacing: 4,
      children: [
        SpringIn(
          key: ValueKey(transfer.heading),
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              transfer.heading,
              style: context.type.displaySmallEmphasized?.copyWith(
                color: _ink(context, transfer),
              ),
            ),
          ),
        ),
        Row(
          spacing: 8,
          children: [
            Icon(
              transfer.isByCode
                  ? Icons.cast_rounded
                  : iconFor(kind ?? .computer),
              size: 20,
              color: soft,
            ),
            Text(
              transfer.peerName,
              maxLines: 1,
              overflow: .ellipsis,
              style: context.type.titleMediumEmphasized?.copyWith(color: soft),
            ).expanded(),
          ],
        ),
      ],
    );
  }
}

class TransferSummary extends StatelessWidget {
  const TransferSummary({
    super.key,
    required this.summary,
    required this.transfer,
  });

  final Summary summary;
  final Transfer transfer;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        summary.lead,
        textAlign: .center,
        style: context.type.titleLargeEmphasized?.copyWith(
          color: _ink(context, transfer),
          fontFeatures: const [.tabularFigures()],
        ),
      ),
      if (summary.detail case final detail?)
        Text(
          detail,
          textAlign: .center,
          style: context.type.bodyLarge?.copyWith(
            color: _softInk(context, transfer),
            fontFeatures: const [.tabularFigures()],
          ),
        ),
    ],
  );
}

class TransferText extends StatelessWidget {
  const TransferText({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) => switch (text) {
    final text? =>
      SelectableText(text, style: context.type.bodyLarge)
          .padding(all: 20)
          .background(
            context.colors.surfaceBright,
            shape: const RoundedRectangleBorder(
              borderRadius: .all(.circular(24)),
            ),
          ),
    null => const SizedBox.shrink(),
  };
}

class TransferFiles extends ConsumerWidget {
  const TransferFiles({super.key, required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paths = transfer.savedPaths;
    return FileList(
      names: paths.isEmpty
          ? transfer.fileNames
          : [for (final path in paths) path.split('/').last],
      ink: _softInk(context, transfer),
      onOpen: paths.isEmpty ? null : (index) => ref.openFile(paths[index]),
    );
  }
}
