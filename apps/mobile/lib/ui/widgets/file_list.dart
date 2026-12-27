import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../format.dart';
import 'modifiers.dart';

const _shownFiles = 4;

class FileList extends StatelessWidget {
  const FileList({super.key, required this.names, this.ink, this.onOpen});

  final List<String> names;
  final Color? ink;
  final ValueChanged<int>? onOpen;

  @override
  Widget build(BuildContext context) {
    final shown = names.length > _shownFiles ? _shownFiles : names.length;
    final open = onOpen;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 3,
      children: [
        for (var index = 0; index < shown; index++)
          _FileRow(
            name: names[index],
            isFirst: index == 0,
            isLast: index == shown - 1,
            onOpen: open == null ? null : () => open(index),
          ),
        if (names.length > shown)
          Text(
            'И ещё ${formatFiles(names.length - shown)}',
            style: context.type.bodyMedium?.copyWith(
              color: ink ?? context.colors.onSurfaceVariant,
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
                color: context.colors.tertiary,
              ),
            ),
        ],
      ).padding(horizontal: 18, vertical: 16),
    ),
  );
}
