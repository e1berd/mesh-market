import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/settings.dart';
import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'palette_picker.dart';
import 'widgets/button_group.dart';

const _modes = <(ThemeMode, String)>[
  (.system, 'Система'),
  (.light, 'Светлая'),
  (.dark, 'Тёмная'),
];

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, required this.me});

  final Identity me;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late final _name = TextEditingController(text: widget.me.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(themeModeProvider).value ?? .system;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        Text('Имя устройства', style: context.type.titleMediumEmphasized),
        TextField(
          controller: _name,
          textInputAction: .done,
          decoration: const InputDecoration(
            helperText: 'Так вас видят другие устройства',
          ),
          onSubmitted: _rename,
        ),
        Text('Тема', style: context.type.titleMediumEmphasized),
        ButtonGroup(
          buttons: [
            for (final (mode, label) in _modes)
              GroupButton(
                label: label,
                isSelected: mode == selected,
                onPressed: () =>
                    ref.read(themeModeProvider.notifier).select(mode),
              ),
          ],
        ),
        Text('Цвет', style: context.type.titleMediumEmphasized),
        const PalettePicker(),
      ],
    );
  }

  void _rename(String value) {
    final name = value.trim();
    if (name.isEmpty) {
      _name.text = widget.me.name;
      return;
    }
    ref.run((node) => node.rename(name: name));
  }
}
