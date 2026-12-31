import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: FundoraColors.royalPurple,
                  foregroundColor: FundoraColors.warmIvory,
                  child: Icon(Icons.person, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fundora Member',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: FundoraColors.royalPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Verified community saver',
                        style: TextStyle(color: FundoraColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.notifications_outlined, color: FundoraColors.royalPurple),
                title: Text('Contribution Reminders'),
                subtitle: Text('Monthly cycle notifications'),
                trailing: Icon(Icons.chevron_right),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.palette_outlined, color: FundoraColors.coral),
                title: Text('Brand Theme'),
                subtitle: Text('Royal Purple · Lavender · Coral · Warm Ivory'),
                trailing: Icon(Icons.chevron_right),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.security_outlined, color: FundoraColors.lavender),
                title: Text('Persistent Session'),
                subtitle: Text('Stay signed in for 7 days until logout'),
                trailing: Icon(Icons.verified_outlined, color: FundoraColors.royalPurple),
              ),
            ],
          ),
        ),
        if (onLogout != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onLogout,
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
  }
}
