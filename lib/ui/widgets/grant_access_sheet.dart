import 'package:declar_ui/declar_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../i18n/strings.g.dart';
import '../../platform/storage_access.dart';
import '../../state/folders_provider.dart';
import 'expressive.dart';

Future<void> showGrantAccessSheet(BuildContext context, FolderConfig folder) {
  if (context.width >= expressiveCompactBreakpoint) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: SizedBox(width: 480, child: _GrantAccessSheet(folder: folder)),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _GrantAccessSheet(folder: folder),
  );
}

class _GrantAccessSheet extends ConsumerStatefulWidget {
  const _GrantAccessSheet({required this.folder});

  final FolderConfig folder;

  @override
  ConsumerState<_GrantAccessSheet> createState() => _GrantAccessSheetState();
}

class _GrantAccessSheetState extends ConsumerState<_GrantAccessSheet> {
  bool _requesting = false;
  bool _stillMissing = false;

  Future<void> _requestAccess() async {
    setState(() {
      _requesting = true;
      _stillMissing = false;
    });
    await ensureStorageAccess();
    ref.invalidate(folderExistsProvider(widget.folder.localPath));
    final exists = await ref.read(
      folderExistsProvider(widget.folder.localPath).future,
    );
    if (!mounted) return;
    if (exists) {
      Navigator.pop(context);
      context.showSnackBar(context.t.overview.grantAccessSheet.granted);
      return;
    }
    setState(() {
      _requesting = false;
      _stillMissing = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.t.overview.grantAccessSheet;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Row(
              crossAxisAlignment: .start,
              children: [
                ExpressiveIconContainer(
                  icon: Icons.lock_open_rounded,
                  color: colors.errorContainer,
                  foregroundColor: colors.onErrorContainer,
                  size: 56,
                  radius: 20,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(t.title).size(21).weight(.w800),
                      const SizedBox(height: 6),
                      Text(
                        t.body(folder: widget.folder.label),
                      ).size(14).color(colors.onSurfaceVariant),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: .stretch,
                spacing: 12,
                children: [
                  _StepRow(number: 1, child: Text(t.step1).size(13)),
                  _StepRow(
                    number: 2,
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(t.step2).size(13),
                        const SizedBox(height: 4),
                        Text(
                          widget.folder.localPath,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ).size(12.5).color(colors.onSurfaceVariant),
                      ],
                    ),
                  ),
                  _StepRow(number: 3, child: Text(t.step3).size(13)),
                ],
              ),
            ),
            if (_stillMissing) ...[
              const SizedBox(height: 12),
              Text(
                t.stillMissing(folder: widget.folder.label),
              ).size(13).color(colors.error),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(t.notNow),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _requesting ? null : _requestAccess,
                    child: _requesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(t.openSettings),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.child});

  final int number;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: .start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('$number').size(13).weight(.w800).color(colors.onPrimary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}
