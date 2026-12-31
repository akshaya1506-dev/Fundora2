import 'package:material_ui/material_ui.dart';

import '../models/fund_models.dart';
import '../services/fundora_api_client.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/financial_charts.dart';
import '../widgets/responsive_layout.dart';

class FundsScreen extends StatefulWidget {
  const FundsScreen({super.key});

  @override
  State<FundsScreen> createState() => _FundsScreenState();
}

class _FundsScreenState extends State<FundsScreen> {
  final List<FundPool> _funds = _seedFunds();
  String? _selectedFundId;
  FundTransactionType? _txFilter;

  static List<FundPool> _seedFunds() {
    return [
      const FundPool(
        id: 'f1',
        name: 'Neighborhood Chit Pool',
        category: 'Savings',
        targetAmount: 120000,
        currentBalance: 96000,
        allocatedAmount: 62000,
        accent: FundoraColors.royalPurple,
        transactions: [
          FundTransaction(
            id: 't1',
            title: 'Monthly Circle Deposit',
            member: 'Asha Rao',
            dateLabel: 'Today, 10:15 AM',
            amount: 5000,
            type: FundTransactionType.deposit,
          ),
          FundTransaction(
            id: 't2',
            title: 'Cycle #12 Payout Reserve',
            member: 'Rohan Kulkarni',
            dateLabel: '28 Dec',
            amount: 32000,
            type: FundTransactionType.allocation,
          ),
          FundTransaction(
            id: 't3',
            title: 'Community Hall Booking',
            member: 'Approved by Admin',
            dateLabel: '24 Dec',
            amount: -8500,
            type: FundTransactionType.expense,
          ),
        ],
      ),
      const FundPool(
        id: 'f2',
        name: 'Emergency Reserve Fund',
        category: 'Emergency',
        targetAmount: 60000,
        currentBalance: 32500,
        allocatedAmount: 15000,
        accent: FundoraColors.coral,
        transactions: [
          FundTransaction(
            id: 't4',
            title: 'Medical Aid Payout',
            member: 'Disbursed to Sneha D.',
            dateLabel: '28 Dec',
            amount: -7500,
            type: FundTransactionType.expense,
          ),
          FundTransaction(
            id: 't5',
            title: 'Health Contingency Buffer',
            member: 'Treasurer Allocation',
            dateLabel: '20 Dec',
            amount: 15000,
            type: FundTransactionType.allocation,
          ),
        ],
      ),
      const FundPool(
        id: 'f3',
        name: 'Festival Savings Pool',
        category: 'Community Event',
        targetAmount: 45000,
        currentBalance: 20000,
        allocatedAmount: 8000,
        accent: FundoraColors.lavender,
        transactions: [
          FundTransaction(
            id: 't6',
            title: 'Festival Circle Deposit',
            member: 'Karthik Iyer',
            dateLabel: '29 Dec',
            amount: 2500,
            type: FundTransactionType.deposit,
          ),
          FundTransaction(
            id: 't7',
            title: 'Decor & Catering Reserve',
            member: 'Committee Allocation',
            dateLabel: '18 Dec',
            amount: 8000,
            type: FundTransactionType.allocation,
          ),
        ],
      ),
    ];
  }

  FundPool? get _selectedFund {
    if (_selectedFundId == null) return null;
    for (final f in _funds) {
      if (f.id == _selectedFundId) return f;
    }
    return null;
  }

  Future<void> _showCreateFundDialog() async {
    final created = await showDialog<FundPool>(
      context: context,
      builder: (context) => _CreateFundDialog(nextIndex: _funds.length + 1),
    );
    if (created == null || !mounted) return;
    setState(() {
      _funds.insert(0, created);
      _selectedFundId = created.id;
      _txFilter = null;
    });
    FundoraApiClient.instance.postJson('/api/funds', {
      'id': created.id,
      'name': created.name,
      'category': created.category,
      'target_amount': created.targetAmount,
      'current_balance': created.currentBalance,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Created fund "${created.name}"'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  Future<void> _showAllocateDialog(FundPool fund) async {
    final result = await showDialog<(String purpose, double amount)>(
      context: context,
      builder: (context) => _AllocateFundDialog(
        fundName: fund.name,
        maxAvailable: fund.unallocatedBalance,
      ),
    );
    if (result == null || !mounted) return;

    final idx = _funds.indexWhere((f) => f.id == fund.id);
    if (idx < 0) return;

    final newTx = FundTransaction(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
      title: result.$1,
      member: 'Allocated by You',
      dateLabel: 'Just now',
      amount: result.$2,
      type: FundTransactionType.allocation,
    );

    setState(() {
      _funds[idx] = fund.copyWith(
        allocatedAmount: fund.allocatedAmount + result.$2,
        transactions: [newTx, ...fund.transactions],
      );
    });
    FundoraApiClient.instance.postJson('/api/funds/allocate', {
      'id': fund.id,
      'amount': result.$2,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Allocated ${formatInr(result.$2)} to "${result.$1}"'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedFund;
    if (selected != null) {
      return _buildFundDetail(context, selected);
    }
    return _buildFundsOverview(context);
  }

  Widget _buildFundsOverview(BuildContext context) {
    final theme = Theme.of(context);
    final totalBalance = _funds.fold<double>(0, (s, f) => s + f.currentBalance);
    final totalTarget = _funds.fold<double>(0, (s, f) => s + f.targetAmount);
    final totalAllocated = _funds.fold<double>(0, (s, f) => s + f.allocatedAmount);
    final totalUnallocated = (totalBalance - totalAllocated).clamp(0.0, double.infinity);

    final slices = [
      for (final fund in _funds)
        AllocationSlice(
          label: fund.name,
          amount: fund.currentBalance,
          color: fund.accent,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= ResponsiveBreakpoints.tablet;
        final isDesktop = constraints.maxWidth >= ResponsiveBreakpoints.desktop;
        final cols = isDesktop ? 4 : (isTablet ? 2 : 1);
        final cardCols = ResponsiveBreakpoints.gridColumns(constraints.maxWidth);
        final innerW = constraints.maxWidth - 32;
        final kpiW = cols == 1 ? double.infinity : (innerW - (cols - 1) * 12) / cols;
        final fundCardW =
            cardCols == 1 ? double.infinity : (innerW - (cardCols - 1) * 14) / cardCols;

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
                      'Fund Management',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Track target amounts, current balances, allocations, and history.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: _showCreateFundDialog,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Create Fund'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _SummaryBox(
                  width: kpiW,
                  label: 'Current Balance',
                  value: formatInr(totalBalance),
                  accent: FundoraColors.royalPurple,
                ),
                _SummaryBox(
                  width: kpiW,
                  label: 'Target Amount',
                  value: formatInr(totalTarget),
                  accent: FundoraColors.lavender,
                ),
                _SummaryBox(
                  width: kpiW,
                  label: 'Allocated',
                  value: formatInr(totalAllocated),
                  accent: FundoraColors.coral,
                ),
                _SummaryBox(
                  width: kpiW,
                  label: 'Unallocated',
                  value: formatInr(totalUnallocated),
                  accent: FundoraColors.royalPurple,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final fund in _funds)
                  SizedBox(
                    width: fundCardW,
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() {
                          _selectedFundId = fund.id;
                          _txFilter = null;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: fund.accent,
                                    foregroundColor: Colors.white,
                                    child: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fund.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          fund.category,
                                          style: const TextStyle(
                                            color: FundoraColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '${formatInr(fund.currentBalance)} / ${formatInr(fund.targetAmount)}',
                                style: const TextStyle(
                                  color: FundoraColors.royalPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: fund.progress,
                                  minHeight: 8,
                                  backgroundColor: FundoraColors.lavenderTint,
                                  color: fund.accent,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Allocated: ${formatInr(fund.allocatedAmount)}',
                                    style: const TextStyle(
                                      color: FundoraColors.textMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${(fund.progress * 100).round()}%',
                                    style: const TextStyle(
                                      color: FundoraColors.coral,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pool Allocation Overview',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: FundAllocationDonutChart(
                        slices: slices,
                        centerLabel: 'Total Balance',
                        centerValue: formatInr(totalBalance),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFundDetail(BuildContext context, FundPool fund) {
    final theme = Theme.of(context);
    final transactions = _txFilter == null
        ? fund.transactions
        : fund.transactions.where((t) => t.type == _txFilter).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _selectedFundId = null),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('All Funds'),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fund.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${fund.category} · Target ${formatInr(fund.targetAmount)}',
                          style: const TextStyle(color: FundoraColors.textMuted),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: fund.unallocatedBalance > 0
                          ? () => _showAllocateDialog(fund)
                          : null,
                      icon: const Icon(Icons.pie_chart_outline, size: 18),
                      label: const Text('Allocate Funds'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _DetailStat('Current Balance', formatInr(fund.currentBalance)),
                    _DetailStat('Allocated', formatInr(fund.allocatedAmount)),
                    _DetailStat('Unallocated', formatInr(fund.unallocatedBalance)),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: fund.allocationRatio,
                    minHeight: 10,
                    backgroundColor: FundoraColors.lavenderTint,
                    color: FundoraColors.coral,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${(fund.allocationRatio * 100).round()}% of current balance allocated',
                  style: const TextStyle(
                    color: FundoraColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              'Transaction History (${transactions.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _txFilter == null,
                  onSelected: (_) => setState(() => _txFilter = null),
                ),
                for (final type in FundTransactionType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _txFilter == type,
                    onSelected: (_) => setState(() => _txFilter = type),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < transactions.length; i++) ...[
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: transactions[i].type == FundTransactionType.expense
                        ? FundoraColors.coralTint
                        : FundoraColors.lavenderTint,
                    child: Icon(
                      transactions[i].type.icon,
                      color: transactions[i].type == FundTransactionType.expense
                          ? FundoraColors.coral
                          : FundoraColors.royalPurple,
                      size: 19,
                    ),
                  ),
                  title: Text(
                    transactions[i].title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${transactions[i].member} · ${transactions[i].dateLabel}'),
                  trailing: Text(
                    formatInr(
                      transactions[i].amount,
                      showSign: transactions[i].type != FundTransactionType.allocation,
                    ),
                    style: TextStyle(
                      color: transactions[i].type == FundTransactionType.expense
                          ? FundoraColors.coral
                          : FundoraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (i < transactions.length - 1) const Divider(height: 1),
              ],
              if (transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No transactions recorded for this filter.',
                    style: TextStyle(color: FundoraColors.textMuted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.width,
    required this.label,
    required this.value,
    required this.accent,
  });

  final double width;
  final String label;
  final String value;
  final Color accent;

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
              Text(
                label,
                style: const TextStyle(
                  color: FundoraColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FundoraColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: FundoraColors.royalPurple,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CreateFundDialog extends StatefulWidget {
  const _CreateFundDialog({required this.nextIndex});

  final int nextIndex;

  @override
  State<_CreateFundDialog> createState() => _CreateFundDialogState();
}

class _CreateFundDialogState extends State<_CreateFundDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '75000');
  final _balanceCtrl = TextEditingController(text: '10000');
  String _category = 'Savings';

  static const _categories = [
    'Savings',
    'Emergency',
    'Community Event',
    'Education',
    'Reserve',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Create Fund',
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
                decoration: const InputDecoration(
                  labelText: 'Fund Name',
                  hintText: 'Solar Roof Reserve',
                ),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'Enter at least 3 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final cat in _categories)
                    DropdownMenuItem(value: cat, child: Text(cat)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Amount (INR)',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid target amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _balanceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Initial Balance (INR)',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or a positive amount';
                  }
                  return null;
                },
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
            final target = double.parse(_targetCtrl.text.trim());
            final initial = double.parse(_balanceCtrl.text.trim());
            Navigator.of(context).pop(
              FundPool(
                id: 'f${widget.nextIndex}',
                name: _nameCtrl.text.trim(),
                category: _category,
                targetAmount: target,
                currentBalance: initial,
                allocatedAmount: 0,
                accent: FundoraColors.royalPurple,
                transactions: initial > 0
                    ? [
                        FundTransaction(
                          id: 'init-${widget.nextIndex}',
                          title: 'Opening Balance Deposit',
                          member: 'Created by You',
                          dateLabel: 'Just now',
                          amount: initial,
                          type: FundTransactionType.deposit,
                        ),
                      ]
                    : const [],
              ),
            );
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _AllocateFundDialog extends StatefulWidget {
  const _AllocateFundDialog({
    required this.fundName,
    required this.maxAvailable,
  });

  final String fundName;
  final double maxAvailable;

  @override
  State<_AllocateFundDialog> createState() => _AllocateFundDialogState();
}

class _AllocateFundDialogState extends State<_AllocateFundDialog> {
  final _formKey = GlobalKey<FormState>();
  final _purposeCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _purposeCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: Text(
        'Allocate from ${widget.fundName}',
        style: const TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available to allocate: ${formatInr(widget.maxAvailable)}',
              style: const TextStyle(
                color: FundoraColors.textMuted,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _purposeCtrl,
              decoration: const InputDecoration(
                labelText: 'Allocation Purpose',
                hintText: 'Scholarships / Payout Reserve',
              ),
              validator: (v) => (v?.trim().length ?? 0) < 3
                  ? 'Enter an allocation purpose'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (INR)',
                prefixText: '₹ ',
              ),
              validator: (v) {
                final parsed = double.tryParse((v ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount';
                }
                if (parsed > widget.maxAvailable) {
                  return 'Exceeds unallocated balance';
                }
                return null;
              },
            ),
          ],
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
              (_purposeCtrl.text.trim(), double.parse(_amountCtrl.text.trim())),
            );
          },
          child: const Text('Allocate'),
        ),
      ],
    );
  }
}
