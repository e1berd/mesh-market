import 'package:mesh_market/core/config.dart';
import 'package:mesh_market/state/sync_schedule_provider.dart';
import 'package:test/test.dart';

void main() {
  test('is active during any configured daily start window', () {
    final config = AppConfig(
      syncNow: false,
      scheduleEnabled: true,
      scheduleTimes: const [8 * 60, 20 * 60],
      scheduleWindowMinutes: 30,
    );

    expect(syncWindowActive(config, DateTime(2026, 6, 29, 8, 10)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 29, 20, 20)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 29, 9)), isFalse);
  });

  test('is inactive on days not selected in the schedule', () {
    final config = AppConfig(
      syncNow: false,
      scheduleEnabled: true,
      scheduleWeekdays: const {1},
      scheduleTimes: const [12 * 60],
      scheduleWindowMinutes: 60,
    );

    expect(syncWindowActive(config, DateTime(2026, 6, 29, 12, 30)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 30, 12, 30)), isFalse);
    expect(syncWindowActive(config, DateTime(2026, 7, 6, 12, 30)), isTrue);
  });

  test('supports selecting multiple weekdays', () {
    final config = AppConfig(
      syncNow: false,
      scheduleEnabled: true,
      scheduleWeekdays: const {1, 3},
      scheduleTimes: const [12 * 60],
      scheduleWindowMinutes: 60,
    );

    expect(syncWindowActive(config, DateTime(2026, 6, 29, 12, 30)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 30, 12, 30)), isFalse);
    expect(syncWindowActive(config, DateTime(2026, 7, 1, 12, 30)), isTrue);
  });

  test('keeps an overnight window active after midnight', () {
    final config = AppConfig(
      syncNow: false,
      scheduleEnabled: true,
      scheduleWeekdays: const {1},
      scheduleTimes: const [23 * 60 + 30],
      scheduleWindowMinutes: 90,
    );

    expect(syncWindowActive(config, DateTime(2026, 6, 29, 23, 45)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 30, 0, 30)), isTrue);
    expect(syncWindowActive(config, DateTime(2026, 6, 30, 23, 45)), isFalse);
  });
}
