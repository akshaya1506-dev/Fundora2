import 'package:material_ui/material_ui.dart';

import 'theme/fundora_theme.dart';
import 'widgets/fundora_shell.dart';
import 'widgets/iphone_preview_frame.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatelessWidget {
  const FundoraApp({
    super.key,
    this.forcePreviewFrame = false,
  });

  final bool forcePreviewFrame;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fundora',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.light,
      darkTheme: FundoraTheme.dark,
      themeMode: ThemeMode.light,
      home: IphonePreviewFrame(
        forcePreview: forcePreviewFrame,
        child: const FundoraShell(),
      ),
    );
  }
}
