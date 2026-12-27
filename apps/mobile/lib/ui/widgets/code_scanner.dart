import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/theme.dart';
import 'message_state.dart';
import 'modifiers.dart';

class CodeScanner extends StatelessWidget {
  const CodeScanner({super.key, required this.onCode});

  final ValueChanged<String> onCode;

  @override
  Widget build(BuildContext context) => MobileScanner(
    onDetect: (capture) {
      final code = capture.barcodes.firstOrNull?.rawValue;
      if (code != null) onCode(code);
    },
    errorBuilder: (_, _) => const MessageState(
      icon: Icons.no_photography_outlined,
      title: 'Камера недоступна',
      detail: 'Разрешите доступ или введите код вручную',
    ),
  );
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _isFound = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: context.colors.surfaceContainer,
      title: const Text('Наведите на код'),
    ),
    body: AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: .circular(44),
        child: CodeScanner(onCode: _finish),
      ),
    ).padding(horizontal: 16, top: 8),
  );

  void _finish(String code) {
    if (_isFound) return;
    _isFound = true;
    Navigator.of(context).pop(code);
  }
}
