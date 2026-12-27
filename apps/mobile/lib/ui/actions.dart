import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge.dart';
import 'package:material_ui/material_ui.dart';

import '../bridge/api/model.dart';
import '../bridge/api/node.dart';
import '../node/providers.dart';

extension NodeActions on WidgetRef {
  Future<T?> run<T>(Future<T> Function(Node node) action) async {
    try {
      return await action(await read(nodeProvider.future));
    } on Object catch (error) {
      _show('Не получилось: ${_reason(error)}');
      return null;
    }
  }

  Future<void> pickAndSend(String deviceId) => run((node) async {
    final files = await FilePicker.pickFiles();
    final paths = [for (final file in files) ?file.path];
    if (paths.isEmpty) return;
    await node.sendFiles(deviceId: deviceId, paths: paths);
    _show('Отправляем ${paths.length == 1 ? 'файл' : 'файлы'}');
  });

  Future<void> pair(String deviceId) async {
    final outcome = await run((node) => node.pairNearby(deviceId: deviceId));
    if (outcome == null) return;
    _show(switch (outcome) {
      PairOutcome.requested => 'Запрос отправлен',
      PairOutcome.paired => 'Устройство сопряжено',
      PairOutcome.unreachable => 'Устройство не отвечает',
    });
  }

  void _show(String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

String _reason(Object error) => switch (error) {
  final AnyhowException it => it.message.split('\n').first,
  _ => '$error',
};
