import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import '../node/providers.dart';
import 'devices_page.dart';
import 'incoming.dart';
import 'pairing_page.dart';
import 'settings_page.dart';
import 'transfers_page.dart';
import 'widgets/message_state.dart';
import 'widgets/modifiers.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  static const _titles = ['Устройства', 'Передачи', 'Настройки'];
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(snapshotProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (snapshot) {
          AsyncData(:final value) => _content(value),
          AsyncError(:final error) => MessageState(
            icon: Icons.error_outline_rounded,
            title: 'Узел не запустился',
            detail: '$error',
            action: FilledButton(
              onPressed: () => ref.invalidate(nodeProvider),
              child: const Text('Повторить'),
            ),
          ).centered(),
          _ => const LoadingIndicator.contained(
            semanticsLabel: 'Запускаем узел',
          ).frame(width: 72, height: 72).centered(),
        },
      ),
      floatingActionButton: _page == 0 && snapshot.hasValue
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PairingPage()),
              ),
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('Добавить'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (page) => setState(() => _page = page),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.devices_outlined),
            selectedIcon: Icon(Icons.devices_rounded),
            label: 'Устройства',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_vert_rounded),
            label: 'Передачи',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }

  Widget _content(Snapshot snapshot) => ListView(
    key: ValueKey(_page),
    padding: const .fromLTRB(16, 24, 16, 112),
    children: [
      Semantics(
        header: true,
        child: Text(_titles[_page], style: context.type.displaySmallEmphasized),
      ).padding(horizontal: 8, bottom: 20),
      Incoming(snapshot: snapshot),
      switch (_page) {
        0 => DevicesPage(snapshot: snapshot),
        1 => TransfersPage(transfers: snapshot.transfers),
        _ => SettingsPage(me: snapshot.me),
      },
    ],
  );
}
