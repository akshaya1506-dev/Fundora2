import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme/fundora_theme.dart';
import 'widgets/fundora_shell.dart';
import 'widgets/iphone_preview_frame.dart';

void main() {
  runApp(const FundoraApp());
}

class FundoraApp extends StatefulWidget {
  const FundoraApp({
    super.key,
    this.forcePreviewFrame = false,
    this.startAuthenticated = false,
    this.authService,
  });

  final bool forcePreviewFrame;
  final bool startAuthenticated;
  final AuthService? authService;

  @override
  State<FundoraApp> createState() => _FundoraAppState();
}

class _FundoraAppState extends State<FundoraApp> {
  late bool _isAuthenticated;

  @override
  void initState() {
    super.initState();
    _isAuthenticated = widget.startAuthenticated;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fundora',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.light,
      darkTheme: FundoraTheme.dark,
      themeMode: ThemeMode.light,
      home: IphonePreviewFrame(
        forcePreview: widget.forcePreviewFrame,
        child: _isAuthenticated
            ? const FundoraShell()
            : LoginScreen(
                authService: widget.authService,
                onLoginSuccess: () => setState(() => _isAuthenticated = true),
              ),
      ),
    );
  }
}
