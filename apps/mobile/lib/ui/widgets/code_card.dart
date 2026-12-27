import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../format.dart';
import 'modifiers.dart';
import 'qr_painter.dart';
import 'springs.dart';

const _copiedFor = Duration(milliseconds: 1800);

class CodeCard extends StatefulWidget {
  const CodeCard({super.key, required this.code, required this.semanticsLabel});

  final String? code;
  final String semanticsLabel;

  @override
  State<CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<CodeCard> {
  Timer? _copied;

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final code = widget.code;
    return Column(
          crossAxisAlignment: .stretch,
          spacing: 20,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: switch (code) {
                null => const LoadingIndicator(
                  semanticsLabel: 'Готовим код',
                ).frame(width: 96, height: 96).centered(),
                final code => SpringIn(
                  child: Semantics(
                    label: widget.semanticsLabel,
                    image: true,
                    child: CustomPaint(
                      painter: QrPainter(
                        text: code,
                        ink: colors.onPrimaryFixed,
                        paper: colors.primaryFixed,
                      ),
                    ),
                  ),
                ),
              },
            ),
            if (code != null) _copyButton(code),
          ],
        )
        .padding(all: 28)
        .background(
          colors.primaryFixed,
          shape: const RoundedRectangleBorder(
            borderRadius: .all(.circular(40)),
          ),
        );
  }

  Widget _copyButton(String code) {
    final ink = context.colors.onPrimaryFixed;
    final isCopied = _copied != null;
    return FilledButton.icon(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 56)),
        backgroundColor: WidgetStatePropertyAll(ink.withValues(alpha: 0.1)),
        foregroundColor: WidgetStatePropertyAll(ink),
      ),
      onPressed: () => _copy(code),
      icon: Icon(isCopied ? Icons.check_rounded : Icons.copy_rounded),
      label: SpringIn(
        key: ValueKey(isCopied),
        child: Text(
          isCopied ? 'Код скопирован' : shortenCode(code),
          maxLines: 1,
          overflow: .ellipsis,
          style: isCopied ? null : const TextStyle(fontFamily: 'monospace'),
        ),
      ),
    );
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    _copied?.cancel();
    setState(
      () => _copied = Timer(_copiedFor, () => setState(() => _copied = null)),
    );
  }
}
