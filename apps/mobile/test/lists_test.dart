import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';
import 'support/samples.dart';

void main() {
  testWidgets('splits transfers into sent and received', (tester) async {
    await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Передачи'));
    await tester.settle();
    expect(find.text('фильм.mkv'), findsOneWidget);
    expect(find.text('смета.pdf'), findsNothing);

    await tester.tap(find.text('Полученные'));
    await tester.settle();
    expect(find.text('фильм.mkv'), findsNothing);
    expect(find.text('смета.pdf'), findsOneWidget);
  });

  testWidgets('shows received files after accepting', (tester) async {
    await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Принять'));
    await tester.settle();
    await tester.tap(find.byTooltip('Свернуть'));
    await tester.settle();
    await tester.tap(find.text('Передачи'));
    await tester.settle();
    expect(find.text('смета.pdf'), findsOneWidget);
  });

  testWidgets('searches the open list', (tester) async {
    await tester.pumpHome(busySnapshot);
    await tester.tap(find.text('Передачи'));
    await tester.settle();
    await tester.tap(find.byTooltip('Поиск по файлам'));
    await tester.settle();
    await tester.enterText(find.byType(TextField), 'ФИЛЬМ');
    await tester.settle();
    expect(find.text('фильм.mkv'), findsOneWidget);
    expect(find.text('a.txt и ещё 1'), findsNothing);
  });

  testWidgets('recolours the app with a chosen palette', (tester) async {
    await tester.pumpHome(emptySnapshot);
    ColorScheme colors() =>
        Theme.of(tester.element(find.text('Настройки').first)).colorScheme;
    await tester.tap(find.text('Настройки'));
    await tester.settle();
    final before = colors().primary;

    await tester.ensureVisible(find.text('Изумруд'));
    await tester.tap(find.text('Изумруд'));
    await tester.settle();
    expect(colors().primary, isNot(before));
    expect(find.bySemanticsLabel('Оттенок своего цвета'), findsNothing);

    await tester.ensureVisible(find.text('Свой цвет'));
    await tester.tap(find.text('Свой цвет'));
    await tester.settle();
    expect(find.bySemanticsLabel('Оттенок своего цвета'), findsOneWidget);
  });
}
