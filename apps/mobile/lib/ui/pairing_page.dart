import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/theme.dart';
import '../node/providers.dart';
import 'actions.dart';
import 'widgets/message_state.dart';
import 'widgets/modifiers.dart';

final pairingCodeProvider = FutureProvider.autoDispose<String>((ref) async {
  final node = await ref.watch(nodeProvider.future);
  ref.onDispose(node.closePairing);
  return node.openPairing();
}, retry: (_, _) => null);

enum _Mode { scan, show }

class PairingPage extends ConsumerStatefulWidget {
  const PairingPage({super.key});

  @override
  ConsumerState<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends ConsumerState<PairingPage> {
  _Mode _mode = .scan;
  bool _isJoining = false;
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: context.colors.surfaceContainer,
      title: const Text('Новое устройство'),
    ),
    body: ListView(
      padding: const .fromLTRB(16, 8, 16, 32),
      children: [
        SegmentedButton<_Mode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: .scan, label: Text('Сканировать')),
            ButtonSegment(value: .show, label: Text('Показать код')),
          ],
          selected: {_mode},
          onSelectionChanged: (selection) =>
              setState(() => _mode = selection.single),
        ).padding(bottom: 20),
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: .circular(44),
            child: switch (_mode) {
              _ when _isJoining => const LoadingIndicator.contained(
                semanticsLabel: 'Подключаемся',
              ).centered(),
              .scan => MobileScanner(
                onDetect: (capture) => _join(capture.barcodes.first.rawValue),
                errorBuilder: (_, _) => const MessageState(
                  icon: Icons.no_photography_outlined,
                  title: 'Камера недоступна',
                  detail: 'Разрешите доступ или введите код вручную',
                ),
              ),
              .show => const _OwnCode(),
            },
          ),
        ),
        if (_mode == .scan)
          TextField(
            controller: _code,
            onSubmitted: _join,
            decoration: InputDecoration(
              hintText: 'Или вставьте код',
              prefixIcon: const Icon(Icons.key_rounded),
              suffixIcon: IconButton(
                tooltip: 'Подключиться',
                onPressed: () => _join(_code.text),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ),
          ).padding(top: 20),
      ],
    ),
  );

  Future<void> _join(String? value) async {
    final code = value?.trim() ?? '';
    if (code.isEmpty || _isJoining) return;
    setState(() => _isJoining = true);
    final isPaired = await ref.run((node) async {
      await node.join(code: code);
      return true;
    });
    if (!mounted) return;
    if (isPaired ?? false) {
      Navigator.of(context).pop();
    } else {
      setState(() => _isJoining = false);
    }
  }
}

class _OwnCode extends ConsumerWidget {
  const _OwnCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(pairingCodeProvider)) {
        AsyncData(:final value) => ColoredBox(
          color: Colors.white,
          child: Column(
            spacing: 8,
            children: [
              QrImageView(
                data: value,
                semanticsLabel: 'Код для сопряжения',
              ).centered().expanded(),
              FilledButton.tonalIcon(
                onPressed: () => Clipboard.setData(ClipboardData(text: value)),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Скопировать код'),
              ),
            ],
          ).padding(all: 20),
        ),
        AsyncError(:final error) => MessageState(
          icon: Icons.error_outline_rounded,
          title: 'Код не создан',
          detail: '$error',
        ),
        _ => const LoadingIndicator.contained(
          semanticsLabel: 'Создаём код',
        ).centered(),
      };
}
