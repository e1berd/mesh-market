import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mesh_market/ui/widgets/m3e_options_menu.dart';

void main() {
  testWidgets('keeps the panel inside the scrolling viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            key: const ValueKey('menu-viewport'),
            controller: scrollController,
            children: [
              const SizedBox(height: 500),
              Align(
                alignment: Alignment.centerRight,
                child: M3EOptionsMenu(
                  actions: [
                    M3EMenuAction(
                      icon: Icons.sync_rounded,
                      label: 'Sync',
                      onSelected: () {},
                    ),
                    M3EMenuAction(
                      icon: Icons.delete_rounded,
                      label: 'Delete',
                      onSelected: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 500),
            ],
          ),
          bottomNavigationBar: const SizedBox(height: 80),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pump(const Duration(seconds: 1));

    final viewport = tester.getRect(
      find.byKey(const ValueKey('menu-viewport')),
    );
    final firstPanel = tester.getRect(
      find.byKey(const ValueKey('m3e-options-menu-panel')),
    );
    expect(firstPanel.left, greaterThanOrEqualTo(viewport.left + 8));
    expect(firstPanel.right, lessThanOrEqualTo(viewport.right - 8));
    expect(firstPanel.top, greaterThanOrEqualTo(viewport.top + 8));
    expect(firstPanel.bottom, lessThanOrEqualTo(viewport.bottom - 8));

    await tester.dragFrom(const Offset(20, 300), const Offset(0, -220));
    await tester.pumpAndSettle();

    final movedPanel = tester.getRect(
      find.byKey(const ValueKey('m3e-options-menu-panel')),
    );
    expect(movedPanel.top, isNot(firstPanel.top));
    expect(movedPanel.top, greaterThanOrEqualTo(viewport.top + 8));
    expect(movedPanel.bottom, lessThanOrEqualTo(viewport.bottom - 8));

    await tester.tapAt(const Offset(20, 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('m3e-options-menu-panel')), findsNothing);
  });

  testWidgets('constrains an oversized panel to the available bounds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(220, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomLeft,
            child: M3EOptionsMenu(
              width: 320,
              actions: List.generate(
                12,
                (index) => M3EMenuAction(
                  icon: Icons.info_rounded,
                  label: 'Information $index',
                  onSelected: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pump(const Duration(seconds: 1));

    final panel = tester.getRect(
      find.byKey(const ValueKey('m3e-options-menu-panel')),
    );
    expect(panel.left, greaterThanOrEqualTo(8));
    expect(panel.right, lessThanOrEqualTo(212));
    expect(panel.top, greaterThanOrEqualTo(8));
    expect(panel.bottom, lessThanOrEqualTo(472));
  });
}
