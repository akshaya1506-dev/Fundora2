import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme/fundora_theme.dart';
import 'widgets/fundora_shell.dart';
import 'widgets/iphone_preview_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
  late final AuthService _authService;
  bool _isAuthenticated = false;
  bool _checkingSession = true;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    if (widget.startAuthenticated) {
      _isAuthenticated = true;
      _checkingSession = false;
    } else {
      _restoreSession();
    }
  }

  Future<void> _restoreSession() async {
    final session = await _authService.restoreSession();
    if (!mounted) return;
    setState(() {
      _isAuthenticated = session != null;
      _checkingSession = false;
    });
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() => _isAuthenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_checkingSession) {
      content = const Scaffold(
        backgroundColor: FundoraColors.warmIvory,
        body: Center(
          child: CircularProgressIndicator(color: FundoraColors.royalPurple),
        ),
      );
    } else if (_isAuthenticated) {
      content = FundoraShell(onLogout: _handleLogout);
    } else {
      content = LoginScreen(
        authService: _authService,
        onLoginSuccess: () => setState(() => _isAuthenticated = true),
      );
    }

    return MaterialApp(
      title: 'Fundora',
      debugShowCheckedModeBanner: false,
      theme: FundoraTheme.light,
      darkTheme: FundoraTheme.dark,
      themeMode: ThemeMode.light,
      home: IphonePreviewFrame(
        forcePreview: widget.forcePreviewFrame,
        child: content,
      ),
    );
  }
}
