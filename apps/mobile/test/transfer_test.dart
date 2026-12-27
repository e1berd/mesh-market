import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hopline/ui/transfer_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';
import 'support/samples.dart';

void main() {
  testWidgets('opens from the list and closes again', (tester) async {
    await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Передачи'));
    await tester.settle();
    await tester.tap(find.text('фильм.mkv'));
    await tester.settle();
    expect(find.text('Отправляем'), findsOneWidget);
    expect(find.text('1,2 ГБ из 1,9 ГБ'), findsOneWidget);

    await tester.tap(find.byTooltip('Свернуть'));
    await tester.settle();
    expect(find.byType(TransferPage), findsNothing);
  });

  testWidgets('opens by itself after accepting', (tester) async {
    await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Принять'));
    await tester.settle();
    expect(find.byType(TransferPage), findsOneWidget);
  });

  testWidgets('sends a text and shows its delivery', (tester) async {
    final snapshot = busySnapshot.withTransfers(const [deliveredText]);
    final node = await tester.pumpHome(snapshot);
    await Scrollable.ensureVisible(
      tester.element(find.text('Текст').first),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Текст').first);
    await tester.settle();
    await tester.enterText(find.byType(TextField), ' привет ');
    await tester.pump();
    await tester.tap(find.textContaining('Отправить на'));
    await tester.settle();
    expect(node.calls, ['text a привет']);
    expect(find.byType(TransferPage), findsOneWidget);
  });

  testWidgets('copies a received text', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied.add(call.arguments);
        return null;
      },
    );
    await tester.pumpHome(
      busySnapshot.withTransfers(const [deliveredText]),
      home: const TransferPage(transferId: 't'),
    );
    expect(find.text('Получено'), findsOneWidget);
    await tester.tap(find.text('Скопировать'));
    await tester.settle();
    expect(copied, [
      {'text': 'Код от двери\n4815'},
    ]);
  });

  testWidgets('renames this device in place', (tester) async {
    final node = await tester.pumpHome(emptySnapshot);
    await tester.tap(find.byTooltip('Изменить имя'));
    await tester.settle();
    await tester.enterText(find.byType(TextField), 'Кухня');
    await tester.testTextInput.receiveAction(.done);
    await tester.settle();
    expect(node.calls, ['rename Кухня']);
  });

  for (final id in ['1', '2', '3']) {
    testWidgets('transfer $id fits a doubled text size', (tester) async {
      await tester.pumpHome(
        busySnapshot,
        textScale: 2,
        home: TransferPage(transferId: id),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
