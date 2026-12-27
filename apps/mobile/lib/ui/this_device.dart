import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../bridge/api/model.dart';
import 'actions.dart';
import 'devices_page.dart';
import 'widgets/modifiers.dart';
import 'widgets/shape_badge.dart';
import 'widgets/springs.dart';

class ThisDevice extends ConsumerStatefulWidget {
  const ThisDevice({super.key, required this.me});

  final Identity me;

  @override
  ConsumerState<ThisDevice> createState() => _ThisDeviceState();
}

class _ThisDeviceState extends ConsumerState<ThisDevice> {
  final _name = TextEditingController();
  bool _isEditing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
          spacing: 20,
          children: [
            ShapeBadge(
              icon: iconFor(widget.me.kind),
              size: 80,
              shape: MaterialShapeBorder(shape: MaterialShapes.cookie12Sided),
              color: colors.primary,
              onColor: colors.onPrimary,
            ),
            (_isEditing ? _editor() : _title(context)).expanded(),
            IconButton(
              tooltip: _isEditing ? 'Сохранить имя' : 'Изменить имя',
              color: colors.onPrimaryContainer,
              onPressed: _isEditing ? _save : _edit,
              icon: Icon(
                _isEditing ? Icons.check_rounded : Icons.edit_outlined,
              ),
            ),
          ],
        )
        .padding(all: 20)
        .background(
          colors.primaryContainer,
          shape: const RoundedRectangleBorder(
            borderRadius: .all(.circular(44)),
          ),
        );
  }

  Widget _title(BuildContext context) {
    final color = context.colors.onPrimaryContainer;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            widget.me.name,
            maxLines: 2,
            overflow: .ellipsis,
            style: context.type.headlineSmallEmphasized?.copyWith(color: color),
          ),
          Text(
            'Это устройство',
            style: context.type.bodyLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _editor() => SpringIn(
    child: TextField(
      controller: _name,
      autofocus: true,
      textInputAction: .done,
      decoration: const InputDecoration(labelText: 'Имя этого устройства'),
      onSubmitted: (_) => _save(),
      onTapOutside: (_) => _save(),
    ),
  );

  void _edit() => setState(() {
    _name.value = TextEditingValue(
      text: widget.me.name,
      selection: .new(baseOffset: 0, extentOffset: widget.me.name.length),
    );
    _isEditing = true;
  });

  void _save() {
    if (!_isEditing) return;
    setState(() => _isEditing = false);
    final name = _name.text.trim();
    if (name.isEmpty || name == widget.me.name) return;
    ref.run((node) => node.rename(name: name));
  }
}
