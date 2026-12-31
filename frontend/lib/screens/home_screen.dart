import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../widgets/responsive_layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onQuickContribute});

  final VoidCallback? onQuickContribute;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isDesktop = constraints.maxWidth >= ResponsiveBreakpoints.desktop;
        final padding = isDesktop ? 28.0 : (isWide ? 24.0 : 16.0);

        final heroCard = _HeroBalanceCard(onQuickContribute: onQuickContribute);
        final statsRow = const _QuickStatsGrid();
        final activityCard = const _RecentContributionsCard();

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: isDesktop ? 6 : 5, child: heroCard),
                  const SizedBox(width: 16),
                  Expanded(flex: isDesktop ? 4 : 5, child: statsRow),
                ],
              )
            else ...[
              heroCard,
              const SizedBox(height: 16),
              statsRow,
            ],
            const SizedBox(height: 20),
            activityCard,
          ],
        );
      },
    );
  }
}

class _HeroBalanceCard extends StatelessWidget {
  const _HeroBalanceCard({this.onQuickContribute});

  final VoidCallback? onQuickContribute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FundoraColors.royalPurple,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FundoraColors.lavender.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Community Pool',
                  style: TextStyle(
                    color: FundoraColors.lavender,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.trending_up, color: FundoraColors.coral, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Total Pooled Savings',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: FundoraColors.lavenderTint,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '₹1,48,500',
            style: theme.textTheme.headlineLarge?.copyWith(
              color: FundoraColors.warmIvory,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '+12.4% growth across 3 active circles',
            style: theme.textTheme.bodySmall?.copyWith(
              color: FundoraColors.lavender,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onQuickContribute ?? () {},
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('New Contribution'),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: FundoraColors.warmIvory,
                  side: const BorderSide(color: FundoraColors.lavender),
                ),
                icon: const Icon(Icons.groups_outlined, size: 18),
                label: const Text('Invite'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStatsGrid extends StatelessWidget {
  const _QuickStatsGrid();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.groups,
                label: 'Active Groups',
                value: '3',
                accent: FundoraColors.lavender,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.flag,
                label: 'Shared Goals',
                value: '5',
                accent: FundoraColors.coral,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.calendar_today,
                label: 'Next Payout',
                value: '14 Jan',
                accent: FundoraColors.royalPurple,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.verified_user,
                label: 'On-Time Rate',
                value: '98%',
                accent: FundoraColors.lavender,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 20),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: FundoraColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentContributionsCard extends StatelessWidget {
  const _RecentContributionsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const items = [
      ('Neighborhood Chit', 'Today, 10:15 AM', '+₹5,000'),
      ('Festival Savings Circle', 'Yesterday', '+₹2,500'),
      ('College Alumni Fund', '27 Dec', '+₹1,200'),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Contributions',
              style: theme.textTheme.titleMedium?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < items.length; i++) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: FundoraColors.lavenderTint,
                  child: const Icon(Icons.savings_outlined, color: FundoraColors.royalPurple),
                ),
                title: Text(
                  items[i].$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(items[i].$2),
                trailing: Text(
                  items[i].$3,
                  style: const TextStyle(
                    color: FundoraColors.coral,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (i < items.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}
