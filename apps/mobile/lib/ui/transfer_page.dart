import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import '../node/providers.dart';
import 'format.dart';
import 'tint.dart';
import 'transfer_actions.dart';
import 'transfer_content.dart';
import 'widgets/modifiers.dart';
import 'widgets/springs.dart';
import 'widgets/transfer_hero.dart';

const _heroSide = 278.0;

class TransferPage extends ConsumerStatefulWidget {
  const TransferPage({super.key, required this.transferId});

  final String transferId;

  @override
  ConsumerState<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends ConsumerState<TransferPage> {
  Transfer? _latest;

  @override
  Widget build(BuildContext context) {
    final transfers = ref.watch(snapshotProvider).value?.transfers ?? const [];
    for (final transfer in transfers) {
      if (transfer.id == widget.transferId) _latest = transfer;
    }
    final transfer = _latest;
    final colors = context.colors;
    return SingleMotionBuilder(
      value: transfer?.state == .completed ? 1 : 0,
      motion: context.effectsSpring,
      builder: (_, wash, child) => Scaffold(
        backgroundColor: Color.lerp(
          colors.surfaceContainer,
          colors.tint(transfer?.direction ?? .outgoing).container,
          wash.clamp(0, 1),
        ),
        body: child,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Align(
              alignment: .centerLeft,
              child: IconButton(
                tooltip: 'Свернуть',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
              ),
            ).padding(horizontal: 8, top: 8),
            if (transfer == null)
              const LoadingIndicator(semanticsLabel: 'Начинаем передачу')
                  .centered()
                  .expanded()
            else ...[
              _TransferBody(transfer: transfer).expanded(),
              TransferActions(transfer: transfer)
                  .padding(horizontal: 16, top: 12, bottom: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _TransferBody extends StatelessWidget {
  const _TransferBody({required this.transfer});

  final Transfer transfer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, area) => SingleChildScrollView(
      padding: const .symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: area.maxHeight),
        child: Column(
          mainAxisAlignment: .spaceBetween,
          crossAxisAlignment: .stretch,
          spacing: 16,
          children: [
            TransferHeading(transfer: transfer).padding(horizontal: 8),
            SpringIn(
              child: TransferHero(transfer: transfer)
                  .frame(width: _heroSide, height: _heroSide),
            ).centered(),
            Column(
              crossAxisAlignment: .stretch,
              spacing: 16,
              children: [
                TransferSummary(summary: transfer.summary, transfer: transfer),
                if (transfer.isText)
                  TransferText(text: transfer.text)
                else
                  TransferFiles(transfer: transfer),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
