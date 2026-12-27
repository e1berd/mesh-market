import '../bridge/api/model.dart';

const _units = ['Б', 'КБ', 'МБ', 'ГБ', 'ТБ'];

String formatBytes(int bytes) {
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < _units.length - 1) {
    value /= 1024;
    unit++;
  }
  final digits = unit == 0 || value >= 100 ? 0 : 1;
  return '${value.toStringAsFixed(digits).replaceFirst('.', ',')} ${_units[unit]}';
}

String formatFiles(int count) {
  final isTeen = count % 100 >= 11 && count % 100 <= 14;
  final word = switch (count % 10) {
    1 when !isTeen => 'файл',
    2 || 3 || 4 when !isTeen => 'файла',
    _ => 'файлов',
  };
  return '$count $word';
}

String formatTitle(List<String> names) => switch (names) {
  [] => 'Файлы',
  [final name] => name,
  [final name, ...final rest] => '$name и ещё ${rest.length}',
};

extension TransferDescription on Transfer {
  bool get isFinished => switch (state) {
    .completed || .declined || .expired || .failed || .cancelled => true,
    _ => false,
  };

  double get progress =>
      totalBytes == 0 ? 0 : (doneBytes / totalBytes).clamp(0, 1);

  String get status => switch (state) {
    .preparing => 'Готовим файлы',
    .waitingForDevice => 'Ждём устройство',
    .waitingForAccept => 'Ждём подтверждения',
    .transferring => '${formatBytes(doneBytes)} из ${formatBytes(totalBytes)}',
    .completed => direction == .incoming ? 'Получено' : 'Доставлено',
    .declined => 'Отклонено',
    .expired => 'Время ожидания вышло',
    .failed => error ?? 'Не удалось передать',
    .cancelled => 'Отменено',
  };
}
