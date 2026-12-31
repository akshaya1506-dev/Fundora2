import 'package:material_ui/material_ui.dart';

import '../models/activity_models.dart';
import '../models/community_models.dart';
import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Asha Rao';
  String _email = 'asha.rao@fundora.app';
  String _phone = '+91 98765 43210';
  String _communityName = 'Neighborhood Chit';
  CommunityRole _communityRole = CommunityRole.administrator;
  String _city = 'Bengaluru';

  int _avatarStyleIndex = 0;
  bool _twoFactorEnabled = true;
  bool _showPhoneToMembers = true;
  bool _showEmailInDirectory = false;
  bool _shareContributionTotals = true;
  String _lastPasswordUpdated = 'Updated 14 days ago';

  static const _avatarOptions = [
    (label: 'Royal Purple', color: FundoraColors.royalPurple, icon: Icons.person),
    (label: 'Coral', color: FundoraColors.coral, icon: Icons.face),
    (label: 'Lavender', color: FundoraColors.lavender, icon: Icons.account_circle),
    (label: 'Logo Mark', color: FundoraColors.deepPurpleSurface, icon: Icons.auto_awesome),
  ];

  String get _initials {
    final parts = _name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'F';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _showPhotoPicker() async {
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: FundoraColors.warmIvory,
        title: const Text(
          'Choose Profile Photo Style',
          style: TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var i = 0; i < _avatarOptions.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).pop(i),
                child: Container(
                  width: 96,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _avatarStyleIndex == i
                        ? FundoraColors.lavenderTint
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _avatarStyleIndex == i
                          ? FundoraColors.royalPurple
                          : FundoraColors.purpleOutline,
                      width: _avatarStyleIndex == i ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: _avatarOptions[i].color,
                        foregroundColor: Colors.white,
                        child: Icon(_avatarOptions[i].icon),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _avatarOptions[i].label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selected == null || !mounted) return;
    setState(() => _avatarStyleIndex = selected);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile photo updated (${_avatarOptions[selected].label})'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final result = await showDialog<_ProfileEditResult>(
      context: context,
      builder: (context) => _EditProfileDialog(
        name: _name,
        email: _email,
        phone: _phone,
        communityName: _communityName,
        city: _city,
        role: _communityRole,
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _name = result.name;
      _email = result.email;
      _phone = result.phone;
      _communityName = result.communityName;
      _city = result.city;
      _communityRole = result.role;
    });
    ActivityLogService.instance.record(
      category: ActivityCategory.accountChange,
      actionTitle: 'Updated Profile Details',
      details: 'Updated contact & community info (${result.communityName})',
      actorName: result.name,
      actorRole: result.role.label,
      actorEmail: result.email,
      actorPhone: result.phone,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile details saved'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (context) => const _ChangePasswordDialog(),
    );
    if (changed != true || !mounted) return;
    setState(() => _lastPasswordUpdated = 'Updated just now');
    ActivityLogService.instance.record(
      category: ActivityCategory.accountChange,
      actionTitle: 'Changed Account Password',
      details: 'Password updated from Profile & Security settings',
      actorName: _name,
      actorRole: _communityRole.label,
      actorEmail: _email,
      actorPhone: _phone,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password updated successfully'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeAvatar = _avatarOptions[_avatarStyleIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;

        final personalCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: activeAvatar.color,
                              foregroundColor: Colors.white,
                              child: Text(
                                _initials,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Positioned(
                              right: -4,
                              bottom: -4,
                              child: Material(
                                color: FundoraColors.coral,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _showPhotoPicker,
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(
                                      Icons.camera_alt_outlined,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_communityRole.label} · $_communityName',
                              style: const TextStyle(
                                color: FundoraColors.textMuted,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _showPhotoPicker,
                          icon: const Icon(Icons.photo_camera_outlined, size: 17),
                          label: const Text('Change Photo'),
                        ),
                        FilledButton.icon(
                          onPressed: _showEditProfileDialog,
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('Edit Profile'),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 28),
                _ProfileDetailRow(Icons.email_outlined, 'Email', _email),
                _ProfileDetailRow(Icons.phone_outlined, 'Mobile Number', _phone),
                _ProfileDetailRow(Icons.location_on_outlined, 'City', _city),
              ],
            ),
          ),
        );

        final communityCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Details',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _ProfileDetailRow(Icons.groups_outlined, 'Primary Circle', _communityName),
                _ProfileDetailRow(Icons.badge_outlined, 'Role', _communityRole.label),
                _ProfileDetailRow(Icons.vpn_key_outlined, 'Invite Code', 'FND-1024'),
                _ProfileDetailRow(Icons.calendar_today_outlined, 'Member Since', '12 Jan 2025'),
              ],
            ),
          ),
        );

        final passwordCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Password & Security',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: FundoraColors.lavenderTint,
                    child: Icon(Icons.lock_outline, color: FundoraColors.royalPurple),
                  ),
                  title: const Text(
                    'Account Password',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_lastPasswordUpdated),
                  trailing: OutlinedButton(
                    onPressed: _showChangePasswordDialog,
                    child: const Text('Change Password'),
                  ),
                ),
                const Divider(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _twoFactorEnabled,
                  onChanged: (val) => setState(() => _twoFactorEnabled = val),
                  title: const Text(
                    'Two-Factor Verification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Require OTP on +91 mobile for new logins'),
                ),
              ],
            ),
          ),
        );

        final privacyCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Options',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _showPhoneToMembers,
                  onChanged: (val) => setState(() => _showPhoneToMembers = val),
                  title: const Text('Show Mobile Number to Members'),
                  subtitle: const Text('Allow verified circle members to view +91 contact'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _showEmailInDirectory,
                  onChanged: (val) => setState(() => _showEmailInDirectory = val),
                  title: const Text('Show Email in Directory'),
                  subtitle: const Text('Display email address on your member profile'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _shareContributionTotals,
                  onChanged: (val) =>
                      setState(() => _shareContributionTotals = val),
                  title: const Text('Share Contribution Totals'),
                  subtitle: const Text('Include your INR total in circle summaries'),
                ),
              ],
            ),
          ),
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            personalCard,
            const SizedBox(height: 16),
            if (isTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: communityCard),
                  const SizedBox(width: 16),
                  Expanded(child: passwordCard),
                ],
              )
            else ...[
              communityCard,
              const SizedBox(height: 16),
              passwordCard,
            ],
            const SizedBox(height: 16),
            privacyCard,
            if (widget.onLogout != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout, color: FundoraColors.coral),
                label: const Text(
                  'Log Out',
                  style: TextStyle(
                    color: FundoraColors.coral,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: FundoraColors.royalPurple),
          const SizedBox(width: 10),
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: FundoraColors.textMuted,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: FundoraColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileEditResult {
  const _ProfileEditResult({
    required this.name,
    required this.email,
    required this.phone,
    required this.communityName,
    required this.city,
    required this.role,
  });

  final String name;
  final String email;
  final String phone;
  final String communityName;
  final String city;
  final CommunityRole role;
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.name,
    required this.email,
    required this.phone,
    required this.communityName,
    required this.city,
    required this.role,
  });

  final String name;
  final String email;
  final String phone;
  final String communityName;
  final String city;
  final CommunityRole role;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _communityCtrl;
  late final TextEditingController _cityCtrl;
  late CommunityRole _role;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _emailCtrl = TextEditingController(text: widget.email);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _communityCtrl = TextEditingController(text: widget.communityName);
    _cityCtrl = TextEditingController(text: widget.city);
    _role = widget.role;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _communityCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Edit Profile',
        style: TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Enter your name' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (!text.contains('@') || !text.contains('.')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
                validator: (v) => (v?.trim().length ?? 0) < 10
                    ? 'Enter a valid mobile number'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _communityCtrl,
                decoration: const InputDecoration(labelText: 'Community Name'),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'Enter community name'
                    : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<CommunityRole>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  for (final r in CommunityRole.values)
                    DropdownMenuItem(value: r, child: Text(r.label)),
                ],
                onChanged: (r) {
                  if (r != null) setState(() => _role = r);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(
              _ProfileEditResult(
                name: _nameCtrl.text.trim(),
                email: _emailCtrl.text.trim(),
                phone: _phoneCtrl.text.trim(),
                communityName: _communityCtrl.text.trim(),
                city: _cityCtrl.text.trim(),
                role: _role,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureNew = true;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Change Password',
        style: TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password'),
              validator: (v) =>
                  (v?.length ?? 0) < 6 ? 'Enter current password' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _newCtrl,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                labelText: 'New Password',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureNew
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
              validator: (v) => (v?.length ?? 0) < 6
                  ? 'Password must be at least 6 characters'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm Password'),
              validator: (v) =>
                  v != _newCtrl.text ? 'Passwords do not match' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(true);
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
