import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bridge/api/model.dart';

final transferTabProvider = NotifierProvider<TransferTab, TransferDirection>(
  TransferTab.new,
);

class TransferTab extends Notifier<TransferDirection> {
  @override
  TransferDirection build() => .outgoing;

  void show(TransferDirection tab) => state = tab;
}
