import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../node/providers.dart';
import 'actions.dart';
import 'broadcast_running.dart';
import 'tint.dart';
import 'widgets/code_scanner.dart';
import 'widgets/modifiers.dart';
import 'widgets/shape_badge.dart';
import 'widgets/spring_route.dart';
import 'widgets/springs.dart';

const _cardShape = RoundedRectangleBorder(borderRadius: .all(.circular(36)));

class BroadcastPage extends ConsumerWidget {
  const BroadcastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final broadcast = ref.watch(snapshotProvider).value?.broadcast;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.colors.surfaceContainer,
        title: const Text('Раздача по коду'),
      ),
      body: SafeArea(
        child: switch (broadcast) {
          null => ListView(
            padding: const .fromLTRB(16, 8, 16, 32),
            children: [
              const SpringIn(child: _ShareCard()).padding(bottom: 12),
              const SpringIn(child: _ReceiveCard()),
            ],
          ),
          final broadcast => RunningBroadcast(broadcast: broadcast),
        },
      ),
    );
  }
}

class _ShareCard extends ConsumerWidget {
  const _ShareCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        TurnIn(
          child: ShapeBadge(
            icon: Icons.cast_rounded,
            size: 112,
            shape: MaterialShapeBorder(shape: MaterialShapes.sunny),
            color: colors.primary,
            onColor: colors.onPrimary,
          ),
        ).centered(),
        Text(
          'Раздать файлы всем',
          textAlign: .center,
          style: context.type.headlineMediumEmphasized?.copyWith(
            color: colors.onPrimaryContainer,
          ),
        ),
        Text(
          'Покажите код или отправьте его в чат. Скачает любой, у кого он есть',
          textAlign: .center,
          style: context.type.bodyLarge?.copyWith(
            color: colors.onPrimaryContainer,
          ),
        ),
        FilledButton(
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, 56)),
          ),
          onPressed: ref.pickAndBroadcast,
          child: const Text('Выбрать файлы'),
        ).padding(top: 8),
      ],
    ).padding(all: 24).background(colors.primaryContainer, shape: _cardShape);
  }
}

class _ReceiveCard extends ConsumerStatefulWidget {
  const _ReceiveCard();

  @override
  ConsumerState<_ReceiveCard> createState() => _ReceiveCardState();
}

class _ReceiveCardState extends ConsumerState<_ReceiveCard> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              Text(
                'Получить по коду',
                style: context.type.titleLargeEmphasized,
              ),
              Row(
                spacing: 8,
                children: [
                  TextField(
                    controller: _code,
                    onSubmitted: ref.receiveByCode,
                    decoration: const InputDecoration(hintText: 'Вставьте код'),
                  ).expanded(),
                  IconButton.filledTonal(
                    tooltip: 'Сканировать код',
                    onPressed: _scan,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                  ).frame(width: 56, height: 56),
                ],
              ),
              FilledButton(
                style: tintedButton(context.colors.tint(.incoming)).copyWith(
                  minimumSize: const WidgetStatePropertyAll(Size(0, 56)),
                ),
                onPressed: () => ref.receiveByCode(_code.text),
                child: const Text('Получить'),
              ),
            ],
          )
          .padding(all: 24)
          .background(context.colors.surfaceBright, shape: _cardShape);

  Future<void> _scan() async {
    final code = await Navigator.of(context)
        .push(SpringRoute<String>(builder: (_) => const ScanPage()));
    if (code != null && mounted) await ref.receiveByCode(code);
  }
}
