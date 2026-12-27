import 'package:material_ui/material_ui.dart';

import '../bridge/api/model.dart';

typedef Tint = ({
  Color strong,
  Color onStrong,
  Color container,
  Color onContainer,
});

extension DirectionTint on ColorScheme {
  Tint tint(TransferDirection direction) => switch (direction) {
    .outgoing => (
      strong: primary,
      onStrong: onPrimary,
      container: primaryContainer,
      onContainer: onPrimaryContainer,
    ),
    .incoming => (
      strong: tertiary,
      onStrong: onTertiary,
      container: tertiaryContainer,
      onContainer: onTertiaryContainer,
    ),
  };
}

ButtonStyle tintedButton(Tint tint) => ButtonStyle(
  backgroundColor: WidgetStatePropertyAll(tint.strong),
  foregroundColor: WidgetStatePropertyAll(tint.onStrong),
);
