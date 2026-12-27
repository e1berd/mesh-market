import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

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

String formatDuration(Duration time) {
  final seconds = (time.inMilliseconds / 1000).round().clamp(1, 1 << 31);
  final (hours, minutes) = (seconds ~/ 3600, seconds ~/ 60 % 60);
  if (hours > 0) return '$hours ч $minutes мин';
  if (minutes == 0) return '$seconds с';
  final rest = seconds % 60;
  return rest == 0 ? '$minutes мин' : '$minutes мин $rest с';
}

String firstLine(String text) => text.trim().split('\n').first;

IconData fileIcon(String name) => switch (name.split('.').last.toLowerCase()) {
  'jpg' || 'jpeg' || 'png' || 'webp' || 'gif' || 'heic' => Icons.image_outlined,
  'mp4' || 'mkv' || 'mov' || 'avi' || 'webm' => Icons.movie_outlined,
  'mp3' || 'm4a' || 'flac' || 'ogg' || 'wav' => Icons.audiotrack_rounded,
  _ => Icons.insert_drive_file_outlined,
};

typedef Summary = ({String lead, String? detail});

extension InviteDescription on Invite {
  String get title => switch (textPreview) {
    final preview? => firstLine(preview),
    null when fileNames.isEmpty => 'Входящие файлы',
    null => formatTitle(fileNames),
  };

  String get detail => textPreview == null
      ? '$sender · ${formatFiles(fileCount)} · ${formatBytes(totalBytes)}'
      : '$sender отправляет текст';
}

String shortenCode(String code) {
  const head = 11;
  const tail = 8;
  if (code.length <= head + tail + 1) return code;
  return '${code.substring(0, head)}…${code.substring(code.length - tail)}';
}

extension BroadcastDescription on Broadcast {
  String get status => switch (this) {
    Broadcast(code: null) => 'Готовим код',
    Broadcast(downloads: 0) => 'Раздаётся',
    _ => 'Раздаётся, скачали $downloads',
  };
}

extension TransferDescription on Transfer {
  String get peerName => isByCode && peer.isEmpty ? 'По коду' : peer;

  bool contains(String query) {
    final searched = isText ? [?text] : fileNames;
    return searched.any((it) => it.toLowerCase().contains(query));
  }

  bool get isFinished => switch (state) {
    .completed || .declined || .expired || .failed || .cancelled => true,
    _ => false,
  };

  double get progress =>
      totalBytes == 0 ? 0 : (doneBytes / totalBytes).clamp(0, 1);

  int get percent => (progress * 100).floor();

  Duration? get remaining => switch (bytesPerSecond) {
    final speed? when speed > 0 => Duration(
      milliseconds: (totalBytes - doneBytes) * 1000 ~/ speed,
    ),
    _ => null,
  };

  String get title =>
      isText ? firstLine(text ?? 'Текст') : formatTitle(fileNames);

  String get heading => switch (state) {
    .preparing => 'Готовим',
    .waitingForDevice => 'Ждём устройство',
    .waitingForAccept => 'Ждём согласия',
    .transferring => direction == .incoming ? 'Получаем' : 'Отправляем',
    .completed => direction == .incoming ? 'Получено' : 'Отправлено',
    .declined => 'Отклонено',
    .expired => 'Время истекло',
    .failed => 'Не получилось',
    .cancelled => 'Отменено',
  };

  Summary get summary {
    if (state == .transferring) {
      final done = '${formatBytes(doneBytes)} из ${formatBytes(totalBytes)}';
      return (
        lead: switch (remaining) {
          final left? => 'Осталось ${formatDuration(left)}',
          null => 'Считаем время',
        },
        detail: switch (bytesPerSecond) {
          final speed? => '$done, ${formatBytes(speed)}/с',
          null => done,
        },
      );
    }
    return (
      lead: isText
          ? 'Текстовое сообщение'
          : '${formatFiles(fileNames.length)}, ${formatBytes(totalBytes)}',
      detail: switch ((state, tookMs)) {
        (.completed, final took?) =>
          'За ${formatDuration(Duration(milliseconds: took))}',
        _ => error,
      },
    );
  }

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
