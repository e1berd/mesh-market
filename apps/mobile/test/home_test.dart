import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/samples.dart';

void main() {
  testWidgets('explains what to do when there are no devices', (tester) async {
    await tester.pumpHome(emptySnapshot);
    expect(find.text('Пока нет устройств'), findsOneWidget);
  });

  testWidgets('accepts an incoming invite', (tester) async {
    final node = await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Принять'));
    await tester.pump();
    expect(node.calls, ['accept i']);
  });

  testWidgets('reports a nearby device that does not answer', (tester) async {
    final node = await tester.pumpHome(busySnapshot);
    await tester.ensureVisible(find.text('Сопрячь'));
    await tester.tap(find.text('Сопрячь'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(node.calls, ['pair c']);
    expect(find.text('Устройство не отвечает'), findsOneWidget);
  });

  testWidgets('cancels only the running transfer', (tester) async {
    final node = await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Передачи'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Отменить'));
    await tester.pump();
    expect(node.calls, ['cancel 1']);
  });

  testWidgets('fits a doubled text size', (tester) async {
    await tester.pumpHome(busySnapshot, textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
