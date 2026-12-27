import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../bridge/api/model.dart';
import '../bridge/api/node.dart';

final nodeProvider = FutureProvider<Node>(
  (ref) async => Node.start(
    dataDir: (await getApplicationSupportDirectory()).path,
    receiveDir: await _receiveDirectory(),
  ),
  retry: (_, _) => null,
);

final snapshotProvider = StreamProvider<Snapshot>((ref) async* {
  final node = await ref.watch(nodeProvider.future);
  yield* node.watch();
}, retry: (_, _) => null);

Future<String> _receiveDirectory() async {
  if (!Platform.isAndroid) {
    return '${(await getApplicationDocumentsDirectory()).path}/Hopline';
  }
  final shared = Directory('/storage/emulated/0/Download/Hopline');
  if (await _canCreate(shared)) return shared.path;
  final own = await getExternalStorageDirectory();
  return '${(own ?? await getApplicationDocumentsDirectory()).path}/Hopline';
}

Future<bool> _canCreate(Directory directory) async {
  final probe = File('${directory.path}/.hopline');
  try {
    await directory.create(recursive: true);
    await probe.writeAsString('');
    await probe.delete();
    return true;
  } on FileSystemException {
    return false;
  }
}
