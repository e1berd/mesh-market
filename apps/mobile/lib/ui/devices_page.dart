import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'widgets/message_state.dart';
import 'widgets/modifiers.dart';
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
      _ThisDevice(me: snapshot.me),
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
                    ? 'В сети · нажмите, чтобы отправить'
                    : 'Не в сети',
                trailing: _DeviceMenu(device: device),
                onTap: () => ref.pickAndSend(device.id),
              ),
          ],
        ),
    ],
  );
}

IconData _iconFor(DeviceKind kind) => switch (kind) {
  .phone => Icons.smartphone_rounded,
  .computer => Icons.laptop_mac_rounded,
};

class _ThisDevice extends StatelessWidget {
  const _ThisDevice({required this.me});

  final Identity me;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        container: true,
        child:
            Row(
                  spacing: 20,
                  children: [
                    ShapeBadge(
                      icon: _iconFor(me.kind),
                      size: 88,
                      shape: MaterialShapeBorder(
                        shape: MaterialShapes.cookie12Sided,
                      ),
                      color: colors.primary,
                      onColor: colors.onPrimary,
                    ),
                    Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          me.name,
                          maxLines: 2,
                          overflow: .ellipsis,
                          style: context.type.headlineSmallEmphasized?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          'Это устройство',
                          style: context.type.bodyLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ).expanded(),
                  ],
                )
                .padding(all: 24)
                .background(
                  colors.primaryContainer,
                  shape: const RoundedRectangleBorder(
                    borderRadius: .all(.circular(44)),
                  ),
                ),
      ),
    );
  }
}

class _DeviceBadge extends StatelessWidget {
  const _DeviceBadge({required this.kind, required this.isActive});

  final DeviceKind kind;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShapeBadge(
      icon: _iconFor(kind),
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
