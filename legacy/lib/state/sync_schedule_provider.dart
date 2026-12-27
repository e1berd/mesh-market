import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import 'app_providers.dart';

bool syncWindowActive(AppConfig config, DateTime now) {
  if (config.syncNow) return true;
  if (!config.scheduleEnabled) return false;
  final today = DateTime(now.year, now.month, now.day);
  for (final dayOffset in [0, -1]) {
    final date = today.add(Duration(days: dayOffset));
    if (!_weekdayAllowed(config, date)) continue;
    for (final minutes in config.scheduleTimes) {
      final start = date.add(Duration(minutes: minutes));
      final end = start.add(Duration(minutes: config.scheduleWindowMinutes));
      if (!now.isBefore(start) && now.isBefore(end)) return true;
    }
  }
  return false;
}

bool _weekdayAllowed(AppConfig config, DateTime date) =>
    config.scheduleWeekdays.contains(date.weekday);

final syncActiveProvider = StreamProvider<bool>((ref) async* {
  final config = ref.watch(configProvider);
  yield syncWindowActive(config, DateTime.now());
  yield* Stream.periodic(
    const Duration(seconds: 20),
    (_) => syncWindowActive(config, DateTime.now()),
  );
});
