import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'format.dart';
import 'this_device.dart';
import 'widgets/button_group.dart';
import 'widgets/message_state.dart';
import 'widgets/shape_badge.dart';
import 'widgets/tile_group.dart';

class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key, required this.snapshot});

  final Snapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: .stretch,
    spacing: 28,
    children: [
      Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          ThisDevice(me: snapshot.me),
          TileGroup(
            tiles: [
              Tile(
                leading: ShapeBadge(
                  icon: Icons.cast_rounded,
                  shape: MaterialShapeBorder(shape: MaterialShapes.sunny),
                  color: context.colors.primaryContainer,
                  onColor: context.colors.onPrimaryContainer,
                ),
                title: 'Раздача по коду',
                detail:
                    snapshot.broadcast?.status ??
                    'Раздать всем или скачать самому',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: ref.openBroadcast,
              ),
            ],
          ),
        ],
      ),
      if (snapshot.nearby.isNotEmpty)
        TileGroup(
          title: 'Рядом',
          tiles: [
            for (final device in snapshot.nearby)
              Tile(
                key: ValueKey(device.id),
                leading: _DeviceBadge(kind: device.kind, isActive: true),
                title: device.name,
                detail: device.code,
                trailing: device.requested
                    ? const LoadingIndicator(semanticsLabel: 'Ждём ответа')
                    : FilledButton.tonal(
                        onPressed: () => ref.pair(device.id),
                        child: const Text('Сопрячь'),
                      ),
              ),
          ],
        ),
      if (snapshot.devices.isEmpty)
        const MessageState(
          icon: Icons.devices_other_rounded,
          title: 'Пока нет устройств',
          detail:
              'Откройте Hopline на другом устройстве в той же сети '
              'или добавьте его по коду',
        )
      else
        TileGroup(
          title: 'Мои устройства',
          tiles: [
            for (final device in snapshot.devices)
              Tile(
                key: ValueKey(device.id),
                leading: _DeviceBadge(
                  kind: device.kind,
                  isActive: device.online,
                ),
                title: device.name,
                detail: device.online
                    ? 'В сети'
                    : 'Не в сети, файлы уйдут позже',
                trailing: _DeviceMenu(device: device),
                footer: ButtonGroup(
                  buttons: [
                    GroupButton(
                      label: 'Файлы',
                      icon: Icons.north_rounded,
                      isFilled: true,
                      onPressed: () => ref.pickAndSend(device.id),
                    ),
                    GroupButton(
                      label: 'Текст',
                      icon: Icons.chat_outlined,
                      onPressed: () => ref.compose(device),
                    ),
                  ],
                ),
              ),
          ],
        ),
    ],
  );
}

IconData iconFor(DeviceKind kind) => switch (kind) {
  .phone => Icons.smartphone_rounded,
  .computer => Icons.laptop_mac_rounded,
};

class _DeviceBadge extends StatelessWidget {
  const _DeviceBadge({required this.kind, required this.isActive});

  final DeviceKind kind;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShapeBadge(
      icon: iconFor(kind),
      shape: MaterialShapeBorder(
        shape: isActive ? MaterialShapes.cookie4Sided : MaterialShapes.circle,
      ),
      color: isActive
          ? colors.secondaryContainer
          : colors.surfaceContainerHighest,
      onColor: isActive ? colors.onSecondaryContainer : colors.onSurfaceVariant,
    );
  }
}

class _DeviceMenu extends ConsumerWidget {
  const _DeviceMenu({required this.device});

  final Device device;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MenuAnchor(
    builder: (_, menu, _) => IconButton(
      tooltip: 'Действия с устройством',
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      icon: const Icon(Icons.more_vert_rounded),
    ),
    menuChildren: [
      MenuItemButton(
        leadingIcon: Icon(
          device.trusted
              ? Icons.notifications_active_outlined
              : Icons.verified_user_outlined,
        ),
        onPressed: () => ref.run(
          (node) =>
              node.setTrusted(deviceId: device.id, trusted: !device.trusted),
        ),
        child: Text(
          device.trusted
              ? 'Спрашивать перед приёмом'
              : 'Принимать без вопросов',
        ),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.link_off_rounded),
        onPressed: () => ref.run((node) => node.forget(deviceId: device.id)),
        child: const Text('Удалить устройство'),
      ),
    ],
  );
}
