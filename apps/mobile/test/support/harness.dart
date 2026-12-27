import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hopline/app/settings.dart';
import 'package:hopline/app/theme.dart';
import 'package:hopline/bridge/api/model.dart';
import 'package:hopline/bridge/api/node.dart';
import 'package:hopline/node/providers.dart';
import 'package:hopline/ui/home.dart';
import 'package:material_ui/material_ui.dart';

class FakeNode extends Fake implements Node {
  final calls = <String>[];

  @override
  Future<String> acceptInvite({required String inviteId}) async {
    calls.add('accept $inviteId');
    return inviteId;
  }

  @override
  Future<String> sendText({
    required String deviceId,
    required String text,
  }) async {
    calls.add('text $deviceId $text');
    return 't';
  }

  @override
  Future<void> rename({required String name}) async =>
      calls.add('rename $name');

  @override
  Future<void> cancelTransfer({required String transferId}) async =>
      calls.add('cancel $transferId');

  @override
  Future<PairOutcome> pairNearby({required String deviceId}) async {
    calls.add('pair $deviceId');
    return .unreachable;
  }
}

class _FixedTheme extends ThemeModeSetting {
  _FixedTheme(this.mode);

  final ThemeMode mode;

  @override
  Future<ThemeMode> build() async => mode;
}

extension SnapshotVariants on Snapshot {
  Snapshot withTransfers(List<Transfer> transfers) => Snapshot(
    me: me,
    devices: devices,
    nearby: nearby,
    pairRequests: pairRequests,
    invites: invites,
    transfers: transfers,
  );
}

extension HomePump on WidgetTester {
  Future<void> settle() async {
    await pump();
    await pump(const Duration(seconds: 1));
  }

  Future<FakeNode> pumpHome(
    Snapshot snapshot, {
    ThemeMode mode = .light,
    double textScale = 1,
    Widget home = const Home(),
  }) async {
    final node = FakeNode();
    view
      ..physicalSize = const Size(412, 915) * 2
      ..devicePixelRatio = 2;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpWidget(
      ProviderScope(
        overrides: [
          nodeProvider.overrideWith((_) async => node),
          snapshotProvider.overrideWith((_) => Stream.value(snapshot)),
          themeModeProvider.overrideWith(() => _FixedTheme(mode)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: hoplineTheme(brandScheme(.light)),
          darkTheme: hoplineTheme(brandScheme(.dark)),
          themeMode: mode,
          home: home,
        ),
      ),
    );
    await pump();
    await pump(const Duration(seconds: 1));
    return node;
  }
}
