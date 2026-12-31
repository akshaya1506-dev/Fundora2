import 'package:material_ui/material_ui.dart';

import '../models/community_models.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/financial_charts.dart';
import '../widgets/responsive_layout.dart';

class _CommunityFinancialRecord {
  const _CommunityFinancialRecord({
    required this.name,
    required this.shortLabel,
    required this.collected,
    required this.expenses,
  });

  final String name;
  final String shortLabel;
  final double collected;
  final double expenses;

  double get remaining => (collected - expenses).clamp(0.0, double.infinity);
  double get utilizationPct =>
      collected <= 0 ? 0 : (expenses / collected) * 100.0;
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  CommunityRole _viewingRole = CommunityRole.administrator;
  final Set<String> _selectedNames = {
    'Neighborhood Chit',
    'Festival Savings Circle',
    'College Alumni Fund',
    'Family Emergency Pool',
  };

  static const List<_CommunityFinancialRecord> _records = [
    _CommunityFinancialRecord(
      name: 'Neighborhood Chit',
      shortLabel: 'Chit',
      collected: 96000,
      expenses: 10900,
    ),
    _CommunityFinancialRecord(
      name: 'Festival Savings Circle',
      shortLabel: 'Festival',
      collected: 38500,
      expenses: 6000,
    ),
    _CommunityFinancialRecord(
      name: 'College Alumni Fund',
      shortLabel: 'Alumni',
      collected: 22400,
      expenses: 7500,
    ),
    _CommunityFinancialRecord(
      name: 'Family Emergency Pool',
      shortLabel: 'Family',
      collected: 20000,
      expenses: 4000,
    ),
  ];

  bool get _isAuthorized =>
      _viewingRole == CommunityRole.administrator ||
      _viewingRole == CommunityRole.treasurer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeRecords = _records
        .where((r) => _selectedNames.contains(r.name))
        .toList();
    final summarySource = activeRecords.isEmpty ? _records : activeRecords;

    final totalCollected =
        summarySource.fold<double>(0, (sum, r) => sum + r.collected);
    final totalExpenses =
        summarySource.fold<double>(0, (sum, r) => sum + r.expenses);
    final remainingBalance =
        (totalCollected - totalExpenses).clamp(0.0, double.infinity);
    final utilizationPct =
        totalCollected <= 0 ? 0.0 : (totalExpenses / totalCollected) * 100.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isDesktop = constraints.maxWidth >= ResponsiveBreakpoints.desktop;
        final cols = isDesktop ? 4 : (isTablet ? 2 : 1);
        final innerW = constraints.maxWidth - 32;
        final kpiW = cols == 1 ? double.infinity : (innerW - (cols - 1) * 12) / cols;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial Analytics',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Monitor collected funds, expenses, balance, and utilisation in INR.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ],
                ),
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<CommunityRole>(
                    initialValue: _viewingRole,
                    isExpanded: true,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Viewing as Role',
                      prefixIcon: Icon(Icons.admin_panel_settings_outlined, size: 18),
                    ),
                    items: [
                      for (final role in CommunityRole.values)
                        DropdownMenuItem(
                          value: role,
                          child: Text(
                            role.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (role) {
                      if (role != null) setState(() => _viewingRole = role);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _AnalyticsKpiCard(
                  width: kpiW,
                  label: 'Collected Money',
                  value: formatInr(totalCollected),
                  subtitle: '${summarySource.length} communities included',
                  icon: Icons.account_balance_wallet_outlined,
                  accent: FundoraColors.royalPurple,
                ),
                _AnalyticsKpiCard(
                  width: kpiW,
                  label: 'Expenses',
                  value: formatInr(totalExpenses),
                  subtitle: 'Verified disbursements',
                  icon: Icons.receipt_long_outlined,
                  accent: FundoraColors.coral,
                ),
                _AnalyticsKpiCard(
                  width: kpiW,
                  label: 'Remaining Balance',
                  value: formatInr(remainingBalance),
                  subtitle: 'Available community pool',
                  icon: Icons.savings_outlined,
                  accent: FundoraColors.royalPurple,
                ),
                _AnalyticsKpiCard(
                  width: kpiW,
                  label: 'Fund Utilisation',
                  value: '${utilizationPct.toStringAsFixed(1)}%',
                  subtitle: utilizationPct < 30
                      ? 'Healthy reserve level'
                      : 'Active disbursement pace',
                  icon: Icons.pie_chart_outline,
                  accent: FundoraColors.lavender,
                  progress: (utilizationPct / 100.0).clamp(0.0, 1.0),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (!_isAuthorized)
              Card(
                color: FundoraColors.coralTint,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: const [
                      Icon(Icons.lock_outline, color: FundoraColors.coral, size: 28),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Restricted Comparison Records',
                              style: TextStyle(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Detailed cross-community financial comparisons are restricted to Administrators and Treasurers. Switch role above to view authorized records.',
                              style: TextStyle(
                                color: FundoraColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Card(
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
                            'Compare Community Financial Records',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: FundoraColors.royalPurple,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Chip(
                            avatar: Icon(
                              Icons.verified_user_outlined,
                              size: 14,
                              color: FundoraColors.royalPurple,
                            ),
                            label: Text(
                              'Authorized View',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final rec in _records)
                            FilterChip(
                              label: Text(rec.name),
                              selected: _selectedNames.contains(rec.name),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedNames.add(rec.name);
                                  } else if (_selectedNames.length > 1) {
                                    _selectedNames.remove(rec.name);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CashFlowBarChart(
                        data: [
                          for (final rec in summarySource)
                            MonthlyCashFlow(
                              month: rec.shortLabel,
                              contributions: rec.collected,
                              expenses: rec.expenses,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isTablet)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monthly Fund Balance Trend (INR)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: FundoraColors.royalPurple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap any point to inspect balance and monthly growth.',
                                style: TextStyle(color: FundoraColors.textMuted, fontSize: 12),
                              ),
                              const SizedBox(height: 12),
                              const FundBalanceLineChart(
                                points: [
                                  MonthlyBalancePoint(month: 'Jul', balance: 62000),
                                  MonthlyBalancePoint(month: 'Aug', balance: 83400),
                                  MonthlyBalancePoint(month: 'Sep', balance: 104600),
                                  MonthlyBalancePoint(month: 'Oct', balance: 118800),
                                  MonthlyBalancePoint(month: 'Nov', balance: 132400),
                                  MonthlyBalancePoint(month: 'Dec', balance: 148500),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Community Financial Performance',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: FundoraColors.royalPurple,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap a community bar to inspect retained savings and utilisation.',
                                style: TextStyle(color: FundoraColors.textMuted, fontSize: 12),
                              ),
                              const SizedBox(height: 12),
                              CommunityPerformanceChart(
                                items: [
                                  for (var i = 0; i < summarySource.length; i++)
                                    CommunityPerformancePoint(
                                      name: summarySource[i].name,
                                      collected: summarySource[i].collected,
                                      expenses: summarySource[i].expenses,
                                      color: i % 3 == 0
                                          ? FundoraColors.royalPurple
                                          : (i % 3 == 1
                                              ? FundoraColors.coral
                                              : FundoraColors.lavender),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly Fund Balance Trend (INR)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const FundBalanceLineChart(
                          points: [
                            MonthlyBalancePoint(month: 'Jul', balance: 62000),
                            MonthlyBalancePoint(month: 'Aug', balance: 83400),
                            MonthlyBalancePoint(month: 'Sep', balance: 104600),
                            MonthlyBalancePoint(month: 'Oct', balance: 118800),
                            MonthlyBalancePoint(month: 'Nov', balance: 132400),
                            MonthlyBalancePoint(month: 'Dec', balance: 148500),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Financial Performance',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        CommunityPerformanceChart(
                          items: [
                            for (var i = 0; i < summarySource.length; i++)
                              CommunityPerformancePoint(
                                name: summarySource[i].name,
                                collected: summarySource[i].collected,
                                expenses: summarySource[i].expenses,
                                color: i % 3 == 0
                                    ? FundoraColors.royalPurple
                                    : (i % 3 == 1
                                        ? FundoraColors.coral
                                        : FundoraColors.lavender),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Community Comparison Table',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: FundoraColors.royalPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Community')),
                            DataColumn(label: Text('Collected')),
                            DataColumn(label: Text('Expenses')),
                            DataColumn(label: Text('Remaining')),
                            DataColumn(label: Text('Utilisation')),
                          ],
                          rows: [
                            for (final rec in summarySource)
                              DataRow(
                                cells: [
                                  DataCell(Text(
                                    rec.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  )),
                                  DataCell(Text(formatInr(rec.collected))),
                                  DataCell(Text(
                                    formatInr(rec.expenses),
                                    style: const TextStyle(color: FundoraColors.coral),
                                  )),
                                  DataCell(Text(
                                    formatInr(rec.remaining),
                                    style: const TextStyle(
                                      color: FundoraColors.royalPurple,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )),
                                  DataCell(Text('${rec.utilizationPct.toStringAsFixed(1)}%')),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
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

class _AnalyticsKpiCard extends StatelessWidget {
  const _AnalyticsKpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.progress,
  });

  final double width;
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(icon, color: accent, size: 17),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: FundoraColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (progress != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: FundoraColors.lavenderTint,
                    color: FundoraColors.coral,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: FundoraColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
