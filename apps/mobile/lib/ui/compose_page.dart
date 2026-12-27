import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'widgets/modifiers.dart';

class ComposePage extends ConsumerStatefulWidget {
  const ComposePage({super.key, required this.device});

  final Device device;

  @override
  ConsumerState<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends ConsumerState<ComposePage> {
  final _text = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: context.colors.surfaceContainer,
      title: const Text('Отправить текст'),
    ),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            expands: true,
            maxLines: null,
            textAlignVertical: .top,
            decoration: const InputDecoration(
              hintText: 'Ссылка, код или любой другой текст',
              border: OutlineInputBorder(
                borderSide: .none,
                borderRadius: .all(.circular(28)),
              ),
            ),
          ).expanded(),
          ListenableBuilder(
            listenable: _text,
            builder: (_, _) => FilledButton(
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(56)),
              ),
              onPressed: _isSending || _text.text.trim().isEmpty ? null : _send,
              child: Text('Отправить на «${widget.device.name}»'),
            ),
          ),
        ],
      ).padding(horizontal: 16, vertical: 16),
    ),
  );

  Future<void> _send() async {
    setState(() => _isSending = true);
    final isSent = await ref.sendText(widget.device.id, _text.text.trim());
    if (mounted && !isSent) setState(() => _isSending = false);
  }
}
