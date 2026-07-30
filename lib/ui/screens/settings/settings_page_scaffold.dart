import 'package:declar_ui/declar_ui.dart';

import '../../widgets/expressive.dart';

class SettingsPageScaffold extends StatelessWidget {
  const SettingsPageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.maxWidth = 960,
    this.embedded = false,
  });

  final String title;
  final List<Widget> children;
  final double maxWidth;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      top: false,
      child: SingleChildScrollView(
        clipBehavior: Clip.hardEdge,
        child: ExpressiveResponsiveCenter(
          maxWidth: embedded ? double.infinity : maxWidth,
          padding: expressiveScreenPadding(
            context,
          ).copyWith(bottom: embedded ? 28 : 24),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              if (embedded)
                Text(title).size(26).weight(.w800).letterSpacing(-.2),
              ...children,
            ],
          ),
        ),
      ),
    );

    if (embedded) return body;

    return Scaffold()
        .appBar(AppBar(title: Text(title).weight(.w800)))
        .body(body);
  }
}
