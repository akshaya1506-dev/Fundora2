import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/financial_charts.dart';
import '../widgets/responsive_layout.dart';

enum _ActivityFilter { all, contributions, expenses }

class _ActivityEntry {
  const _ActivityEntry({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isContribution,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final double amount;
  final bool isContribution;
  final IconData icon;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onQuickContribute,
    this.onDownloadReport,
  });

  final VoidCallback? onQuickContribute;
  final VoidCallback? onDownloadReport;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  static const double _totalFunds = 148500;
  static const double _totalContributions = 176900;
  static const double _totalExpenses = 28400;
  static const double _availableBalance = 120100;

  static const _cashFlow = [
    MonthlyCashFlow(month: 'Jul', contributions: 22000, expenses: 4200),
    MonthlyCashFlow(month: 'Aug', contributions: 26500, expenses: 5100),
    MonthlyCashFlow(month: 'Sep', contributions: 24800, expenses: 3600),
    MonthlyCashFlow(month: 'Oct', contributions: 31200, expenses: 6800),
    MonthlyCashFlow(month: 'Nov', contributions: 34400, expenses: 4100),
    MonthlyCashFlow(month: 'Dec', contributions: 38000, expenses: 4600),
  ];

  static const _allocations = [
    AllocationSlice(
      label: 'Available Balance',
      amount: _availableBalance,
      color: FundoraColors.royalPurple,
    ),
    AllocationSlice(
      label: 'Reserve Pool',
      amount: 28400,
      color: FundoraColors.lavender,
    ),
    AllocationSlice(
      label: 'Expenses Disbursed',
      amount: _totalExpenses,
      color: FundoraColors.coral,
    ),
  ];

  static const _activities = [
    _ActivityEntry(
      title: 'Neighborhood Chit Contribution',
      subtitle: 'Today, 10:15 AM · Circle #12',
      amount: 5000,
      isContribution: true,
      icon: Icons.savings_outlined,
    ),
    _ActivityEntry(
      title: 'Community Hall Booking',
      subtitle: 'Yesterday · Approved expense',
      amount: -8500,
      isContribution: false,
      icon: Icons.receipt_long_outlined,
    ),
    _ActivityEntry(
      title: 'Festival Savings Circle',
      subtitle: '29 Dec · Member deposit',
      amount: 2500,
      isContribution: true,
      icon: Icons.groups_outlined,
    ),
    _ActivityEntry(
      title: 'Medical Aid Payout',
      subtitle: '28 Dec · Disbursed to Asha R.',
      amount: -7500,
      isContribution: false,
      icon: Icons.medical_services_outlined,
    ),
    _ActivityEntry(
      title: 'College Alumni Fund',
      subtitle: '27 Dec · Monthly auto-deposit',
      amount: 1200,
      isContribution: true,
      icon: Icons.school_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredActivities = _activities.where((entry) {
      return switch (_filter) {
        _ActivityFilter.all => true,
        _ActivityFilter.contributions => entry.isContribution,
        _ActivityFilter.expenses => !entry.isContribution,
      };
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isDesktop = constraints.maxWidth >= ResponsiveBreakpoints.desktop;
        final padding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);

        final kpiCols = isDesktop ? 4 : (isTablet ? 2 : 1);
        final innerWidth = constraints.maxWidth - padding * 2;
        final kpiWidth = kpiCols == 1
            ? double.infinity
            : (innerWidth - (kpiCols - 1) * 12) / kpiCols;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            _HeroSummaryCard(
              totalFunds: _totalFunds,
              availableBalance: _availableBalance,
              onQuickContribute: widget.onQuickContribute,
              onDownloadReport: widget.onDownloadReport,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: kpiWidth,
                  child: _KpiMetricCard(
                    label: 'Total Funds',
                    value: formatInr(_totalFunds),
                    trend: '+12.4% vs last month',
                    icon: Icons.account_balance_wallet_outlined,
                    accent: FundoraColors.royalPurple,
                  ),
                ),
                SizedBox(
                  width: kpiWidth,
                  child: _KpiMetricCard(
                    label: 'Contributions',
                    value: formatInr(_totalContributions),
                    trend: '+14.2% this quarter',
                    icon: Icons.arrow_downward_rounded,
                    accent: FundoraColors.lavender,
                  ),
                ),
                SizedBox(
                  width: kpiWidth,
                  child: _KpiMetricCard(
                    label: 'Expenses',
                    value: formatInr(_totalExpenses),
                    trend: '-3.1% vs budget',
                    icon: Icons.arrow_upward_rounded,
                    accent: FundoraColors.coral,
                  ),
                ),
                SizedBox(
                  width: kpiWidth,
                  child: _KpiMetricCard(
                    label: 'Available Balance',
                    value: formatInr(_availableBalance),
                    trend: '80.9% liquid ready',
                    icon: Icons.savings_outlined,
                    accent: FundoraColors.royalPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (isTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: isDesktop ? 7 : 6,
                    child: _CashFlowCard(data: _cashFlow),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: isDesktop ? 5 : 4,
                    child: _AllocationCard(
                      slices: _allocations,
                      centerValue: formatInr(_totalFunds),
                    ),
                  ),
                ],
              )
            else ...[
              _CashFlowCard(data: _cashFlow),
              const SizedBox(height: 16),
              _AllocationCard(
                slices: _allocations,
                centerValue: formatInr(_totalFunds),
              ),
            ],
            const SizedBox(height: 18),
            _RecentActivitiesCard(
              activities: filteredActivities,
              selectedFilter: _filter,
              onFilterChanged: (filter) => setState(() => _filter = filter),
            ),
          ],
        );
      },
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.totalFunds,
    required this.availableBalance,
    this.onQuickContribute,
    this.onDownloadReport,
  });

  final double totalFunds;
  final double availableBalance;
  final VoidCallback? onQuickContribute;
  final VoidCallback? onDownloadReport;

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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FundoraColors.lavender.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Community Pool · INR',
                  style: TextStyle(
                    color: FundoraColors.lavender,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'Available: ${formatInr(availableBalance)}',
                style: const TextStyle(
                  color: FundoraColors.lavenderTint,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
            formatInr(totalFunds),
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
                onPressed: onQuickContribute,
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('New Contribution'),
              ),
              OutlinedButton.icon(
                onPressed: onDownloadReport,
                style: OutlinedButton.styleFrom(
                  foregroundColor: FundoraColors.warmIvory,
                  side: const BorderSide(color: FundoraColors.lavender),
                ),
                icon: const Icon(Icons.assessment_outlined, size: 18),
                label: const Text('Download Report'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: accent.withValues(alpha: 0.14),
                  child: Icon(icon, color: accent, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: FundoraColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              trend,
              style: TextStyle(
                color: accent == FundoraColors.coral
                    ? FundoraColors.coral
                    : FundoraColors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({required this.data});

  final List<MonthlyCashFlow> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contributions vs Expenses (INR)',
              style: theme.textTheme.titleMedium?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              '6-month cash flow overview',
              style: TextStyle(color: FundoraColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 14),
            CashFlowBarChart(data: data),
          ],
        ),
      ),
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({
    required this.slices,
    required this.centerValue,
  });

  final List<AllocationSlice> slices;
  final String centerValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fund Allocation',
              style: theme.textTheme.titleMedium?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Distribution across pools',
              style: TextStyle(color: FundoraColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Center(
              child: FundAllocationDonutChart(
                slices: slices,
                centerLabel: 'Total',
                centerValue: centerValue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentActivitiesCard extends StatelessWidget {
  const _RecentActivitiesCard({
    required this.activities,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final List<_ActivityEntry> activities;
  final _ActivityFilter selectedFilter;
  final ValueChanged<_ActivityFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Recent Activities',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: selectedFilter == _ActivityFilter.all,
                      onSelected: (_) => onFilterChanged(_ActivityFilter.all),
                    ),
                    ChoiceChip(
                      label: const Text('Contributions'),
                      selected: selectedFilter == _ActivityFilter.contributions,
                      onSelected: (_) => onFilterChanged(_ActivityFilter.contributions),
                    ),
                    ChoiceChip(
                      label: const Text('Expenses'),
                      selected: selectedFilter == _ActivityFilter.expenses,
                      onSelected: (_) => onFilterChanged(_ActivityFilter.expenses),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < activities.length; i++) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: activities[i].isContribution
                      ? FundoraColors.lavenderTint
                      : FundoraColors.coralTint,
                  child: Icon(
                    activities[i].icon,
                    color: activities[i].isContribution
                        ? FundoraColors.royalPurple
                        : FundoraColors.coral,
                    size: 20,
                  ),
                ),
                title: Text(
                  activities[i].title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(activities[i].subtitle),
                trailing: Text(
                  formatInr(activities[i].amount, showSign: true),
                  style: TextStyle(
                    color: activities[i].isContribution
                        ? FundoraColors.royalPurple
                        : FundoraColors.coral,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (i < activities.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}
