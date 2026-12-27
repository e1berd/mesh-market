import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import '../node/providers.dart';
import 'actions.dart';
import 'devices_page.dart';
import 'format.dart';
import 'widgets/modifiers.dart';
import 'widgets/springs.dart';

const _shownFiles = 4;

Color _ink(BuildContext context, Transfer transfer) =>
    transfer.state == .completed
    ? context.colors.onPrimaryContainer
    : context.colors.onSurface;

Color _softInk(BuildContext context, Transfer transfer) =>
    transfer.state == .completed
    ? context.colors.onPrimaryContainer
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
            Icon(iconFor(kind ?? .computer), size: 20, color: soft),
            Text(
              transfer.peer,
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
    final names = paths.isEmpty
        ? transfer.fileNames
        : [for (final path in paths) path.split('/').last];
    final shown = names.length > _shownFiles ? _shownFiles : names.length;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 3,
      children: [
        for (var index = 0; index < shown; index++)
          _FileRow(
            name: names[index],
            isFirst: index == 0,
            isLast: index == shown - 1,
            onOpen: paths.isEmpty ? null : () => ref.openFile(paths[index]),
          ),
        if (names.length > shown)
          Text(
            'И ещё ${formatFiles(names.length - shown)}',
            style: context.type.bodyMedium?.copyWith(
              color: _softInk(context, transfer),
            ),
          ).padding(horizontal: 20, top: 6),
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.isFirst,
    required this.isLast,
    required this.onOpen,
  });

  final String name;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceBright,
    clipBehavior: .antiAlias,
    borderRadius: .vertical(
      top: .circular(isFirst ? 24 : 6),
      bottom: .circular(isLast ? 24 : 6),
    ),
    child: InkWell(
      onTap: onOpen,
      child: Row(
        spacing: 14,
        children: [
          Icon(fileIcon(name), size: 22, color: context.colors.onSurface),
          Text(
            name,
            maxLines: 1,
            overflow: .ellipsis,
            style: context.type.titleSmallEmphasized,
          ).expanded(),
          if (onOpen != null)
            Text(
              'Открыть',
              style: context.type.labelLargeEmphasized?.copyWith(
                color: context.colors.primary,
              ),
            ),
        ],
      ).padding(horizontal: 18, vertical: 16),
    ),
  );
}
