part of 'm3e_options_menu.dart';

class M3EMenuAction {
  const M3EMenuAction({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onSelected;
  final bool destructive;
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.action, required this.onTap});

  final M3EMenuAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = action.destructive ? colors.error : colors.onSurface;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(action.icon, size: 20, color: foreground),
              const SizedBox(width: 14),
              Expanded(
                child: Text(action.label)
                    .size(14)
                    .weight(.w700)
                    .color(foreground)
                    .maxLines(1)
                    .overflow(.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
