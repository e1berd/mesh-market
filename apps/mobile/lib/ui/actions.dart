import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../bridge/api/model.dart';
import '../bridge/api/node.dart';
import '../node/providers.dart';
import 'broadcast_page.dart';
import 'compose_page.dart';
import 'transfer_page.dart';
import 'transfer_tab.dart';
import 'widgets/spring_route.dart';

const _files = MethodChannel('hopline/files');

extension NodeActions on WidgetRef {
  Future<T?> run<T>(Future<T> Function(Node node) action) async {
    try {
      return await action(await read(nodeProvider.future));
    } on Object catch (error) {
      _show('Не получилось: ${_reason(error)}');
      return null;
    }
  }

  Future<void> pickAndSend(String deviceId) async {
    final id = await run((node) async {
      final files = await FilePicker.pickFiles();
      final paths = [for (final file in files) ?file.path];
      if (paths.isEmpty) return null;
      return node.sendFiles(deviceId: deviceId, paths: paths);
    });
    if (id == null) return;
    _showTab(.outgoing);
    showTransfer(id);
  }

  Future<void> pickAndBroadcast() => run((node) async {
    final files = await FilePicker.pickFiles();
    final paths = [for (final file in files) ?file.path];
    if (paths.isNotEmpty) await node.startBroadcast(paths: paths);
  });

  Future<void> receiveByCode(String text) async {
    final code = text.trim();
    if (code.isEmpty) return;
    try {
      final node = await read(nodeProvider.future);
      final id = await node.receiveByCode(code: code);
      _showTab(.incoming);
      showTransfer(id);
    } on Object {
      _show('Код не подошёл. Скопируйте его целиком');
    }
  }

  Future<void> share(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  void openBroadcast() =>
      Navigator.of(context)
          .push(SpringRoute<void>(builder: (_) => const BroadcastPage()));

  void _showTab(TransferDirection tab) {
    if (context.mounted) read(transferTabProvider.notifier).show(tab);
  }

  Future<bool> sendText(String deviceId, String text) async {
    final id = await run(
      (node) => node.sendText(deviceId: deviceId, text: text),
    );
    if (id == null) return false;
    _showTab(.outgoing);
    showTransfer(id, isReplacing: true);
    return true;
  }

  Future<void> accept(String inviteId) async {
    final id = await run((node) => node.acceptInvite(inviteId: inviteId));
    if (id == null) return;
    _showTab(.incoming);
    showTransfer(id);
  }

  void compose(Device device) =>
      Navigator.of(context)
          .push(SpringRoute<void>(builder: (_) => ComposePage(device: device)));

  void showTransfer(String id, {bool isReplacing = false}) {
    if (!context.mounted) return;
    final page = SpringRoute<void>(
      builder: (_) => TransferPage(transferId: id),
    );
    final navigator = Navigator.of(context);
    isReplacing || !(ModalRoute.of(context)?.isFirst ?? true)
        ? navigator.pushReplacement(page)
        : navigator.push(page);
  }

  Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _show('Текст скопирован');
  }

  Future<void> openFile(String path) async {
    final isOpened = await _files.invokeMethod<bool>('openFile', path);
    if (isOpened != true) _show('Не получилось открыть файл');
  }

  Future<void> openFolder(String path) async {
    final isOpened = await _files.invokeMethod<bool>('openFolder', path);
    if (isOpened != true) _show('Файлы лежат в «Загрузки/Hopline»');
  }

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
