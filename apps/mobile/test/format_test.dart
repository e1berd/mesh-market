import 'package:flutter_test/flutter_test.dart';
import 'package:hopline/ui/format.dart';

void main() {
  test('formats sizes', () {
    expect(formatBytes(0), '0 Б');
    expect(formatBytes(1536), '1,5 КБ');
    expect(formatBytes(2000000000), '1,9 ГБ');
  });

  test('declines the word for files', () {
    expect(formatFiles(1), '1 файл');
    expect(formatFiles(3), '3 файла');
    expect(formatFiles(11), '11 файлов');
    expect(formatFiles(22), '22 файла');
  });

  test('spells out durations', () {
    expect(formatDuration(const Duration(milliseconds: 200)), '1 с');
    expect(formatDuration(const Duration(seconds: 108)), '1 мин 48 с');
    expect(formatDuration(const Duration(seconds: 7260)), '2 ч 1 мин');
  });

  test('summarises long lists', () {
    expect(formatTitle(['a', 'b', 'c']), 'a и ещё 2');
  });
}
