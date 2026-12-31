import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';
import '../services/auth_service.dart';
import '../theme/fundora_theme.dart';
import '../utils/input_validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    this.authService,
  });

  final VoidCallback onRegisterSuccess;
  final AuthService? authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _communityNameController = TextEditingController();
  final _cityController = TextEditingController();

  late final AuthService _authService;
  String _selectedRole = 'Member';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _statusMessage;
  bool _statusIsError = false;

  static const _roles = ['Member', 'Treasurer', 'Organizer'];

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _communityNameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final result = await _authService.register(
      name: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
      communityName: _communityNameController.text,
      communityRole: _selectedRole,
      city: _cityController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _statusMessage = result.message;
      _statusIsError = !result.success;
    });

    if (result.success) {
      widget.onRegisterSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Join Fundora',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Set up your profile and community savings circle',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: FundoraColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel('Personal Details'),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            hintText: 'Asha Rao',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: InputValidators.validateName,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            hintText: 'asha@example.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: InputValidators.validateEmail,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: InputDecoration(
                            labelText: 'Indian Mobile Number',
                            hintText: '9876543210',
                            counterText: '',
                            prefixIcon: Container(
                              margin: const EdgeInsets.only(right: 10, left: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: FundoraColors.lavenderTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                '+91',
                                style: TextStyle(
                                  color: FundoraColors.royalPurple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                          ),
                          validator: InputValidators.validateIndianMobile,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Letters & numbers (min 6 chars)',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: InputValidators.validateStrongPassword,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            hintText: 'Re-enter your password',
                            prefixIcon: const Icon(Icons.lock_reset_outlined),
                            suffixIcon: IconButton(
                              tooltip: _obscureConfirmPassword
                                  ? 'Show confirm password'
                                  : 'Hide confirm password',
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirmPassword = !_obscureConfirmPassword,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        _SectionLabel('Community Details'),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _communityNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Community / Circle Name',
                            hintText: 'Sunrise Savings Circle',
                            prefixIcon: Icon(Icons.groups_outlined),
                          ),
                          validator: (value) {
                            if ((value?.trim().length ?? 0) < 3) {
                              return 'Enter a community name (at least 3 characters)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedRole,
                          decoration: const InputDecoration(
                            labelText: 'Role in Community',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          items: [
                            for (final role in _roles)
                              DropdownMenuItem(value: role, child: Text(role)),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedRole = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _cityController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'City / Area (Optional)',
                            hintText: 'Bengaluru',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                        ),
                        if (_statusMessage != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _statusIsError
                                  ? FundoraColors.coralTint
                                  : FundoraColors.lavenderTint,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                color: _statusIsError
                                    ? const Color(0xFF9F231B)
                                    : FundoraColors.royalPurple,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _isLoading ? null : _submitRegistration,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Create Account',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: FundoraColors.ivoryContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: FundoraColors.purpleOutline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Backend: ${_authService.baseUrl}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: FundoraColors.textMuted,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final health = await _authService.checkHealth();
                                      if (!mounted) return;
                                      setState(() {
                                        _statusMessage = health.message;
                                        _statusIsError = !health.success;
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Test Connection',
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: const Text('LAN Phone', style: TextStyle(fontSize: 11)),
                                    selected: ApiConfig.activeTarget == BackendTarget.physicalDevice,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) => setState(
                                      () => ApiConfig.selectTarget(BackendTarget.physicalDevice),
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: const Text('Emulator (10.0.2.2)', style: TextStyle(fontSize: 11)),
                                    selected: ApiConfig.activeTarget == BackendTarget.androidEmulator,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) => setState(
                                      () => ApiConfig.selectTarget(BackendTarget.androidEmulator),
                                    ),
                                  ),
                                  ChoiceChip(
                                    label: const Text('Localhost', style: TextStyle(fontSize: 11)),
                                    selected: ApiConfig.activeTarget == BackendTarget.windowsLocalhost,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) => setState(
                                      () => ApiConfig.selectTarget(BackendTarget.windowsLocalhost),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Already have an account? Sign In',
                            style: TextStyle(
                              color: FundoraColors.royalPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: FundoraColors.royalPurple,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }
}
