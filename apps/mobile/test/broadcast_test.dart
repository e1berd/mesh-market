import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hopline/ui/broadcast_page.dart';
import 'package:hopline/ui/transfer_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';
import 'support/samples.dart';

void main() {
  final broadcasting = emptySnapshot.withBroadcast(runningBroadcast);

  testWidgets('opens from the devices page', (tester) async {
    await tester.pumpHome(emptySnapshot);
    await tester.tap(find.text('Раздача по коду'));
    await tester.settle();
    expect(find.text('Раздать файлы всем'), findsOneWidget);
  });

  testWidgets('copies the whole code with a tap', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied.add(call.arguments);
        return null;
      },
    );
    await tester.pumpHome(broadcasting, home: const BroadcastPage());
    await tester.tap(find.text('blobacdx7ke…t4w9fq2m'));
    await tester.settle();
    expect(find.text('Код скопирован'), findsOneWidget);
    expect(copied, [
      {'text': 'blobacdx7kexamplet4w9fq2m'},
    ]);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Код скопирован'), findsNothing);
  });

  testWidgets('stops from the sent list', (tester) async {
    final node = await tester.pumpHome(broadcasting);
    await tester.tap(find.text('Передачи'));
    await tester.settle();
    expect(find.textContaining('скачали 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Остановить раздачу'));
    await tester.pump();
    expect(node.calls, ['stop broadcast']);
  });

  testWidgets('receives by a pasted code', (tester) async {
    final node = await tester.pumpHome(
      busySnapshot,
      home: const BroadcastPage(),
    );
    await tester.enterText(find.byType(TextField), ' blob1 ');
    await tester.ensureVisible(find.text('Получить'));
    await tester.tap(find.text('Получить'));
    await tester.settle();
    expect(node.calls, ['receive blob1']);
    expect(find.byType(TransferPage), findsOneWidget);
  });

  testWidgets('explains a wrong code', (tester) async {
    await tester.pumpHome(emptySnapshot, home: const BroadcastPage());
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.ensureVisible(find.text('Получить'));
    await tester.tap(find.text('Получить'));
    await tester.settle();
    expect(find.textContaining('Код не подошёл'), findsOneWidget);
  });

  for (final snapshot in [emptySnapshot, broadcasting]) {
    testWidgets('fits a doubled text size', (tester) async {
      await tester.pumpHome(
        snapshot,
        textScale: 2,
        home: const BroadcastPage(),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
