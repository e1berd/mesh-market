# Hopline

Прямая передача файлов между своими устройствами. Файлы идут от устройства к устройству; если прямой путь невозможен, зашифрованный трафик проходит через публичный relay iroh.

| Каталог | Что внутри |
| --- | --- |
| `crates/core` | Общее ядро на Rust: устройства, сопряжение, передачи |
| `crates/ffi` | Мост ядра во Flutter (flutter_rust_bridge) |
| `apps/desktop` | Приложение для компьютера на GPUI |
| `apps/mobile` | Приложение для Android и iOS на Flutter |
| `third_party/dashbeam` | Движок DashBeam (submodule, AGPL-3.0) |
| `legacy` | Прежний Mesh Market |

## Запуск

```sh
task setup
task desktop
task mobile
task check
```

Все команды показывает `task`. Для сборки под Android нужен NDK. Поддержка X11 на Linux включается через `--features x11` и требует `libxkbcommon-x11-dev`.

Лицензия: AGPL-3.0.
