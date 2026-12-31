import 'package:material_ui/material_ui.dart';

import '../models/expense_models.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/responsive_layout.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final List<ExpenseRecord> _expenses = _seedExpenses();
  ExpenseCategory? _categoryFilter;
  String _searchQuery = '';

  static List<ExpenseRecord> _seedExpenses() {
    return [
      const ExpenseRecord(
        id: 'exp-101',
        category: ExpenseCategory.venue,
        amount: 8500,
        dateLabel: '30 Dec 2026',
        description: 'Community Hall Booking for annual meetup',
        receiptFileName: 'receipt_hall_booking.pdf',
        approvedBy: 'Approved by 8 members',
      ),
      const ExpenseRecord(
        id: 'exp-102',
        category: ExpenseCategory.medical,
        amount: 7500,
        dateLabel: '28 Dec 2026',
        description: 'Medical Aid Payout for member emergency',
        receiptFileName: 'hospital_bill_dec26.png',
        approvedBy: 'Approved by Administrator',
      ),
      const ExpenseRecord(
        id: 'exp-103',
        category: ExpenseCategory.audit,
        amount: 2400,
        dateLabel: '22 Dec 2026',
        description: 'Quarterly Audit & Record Fee',
        receiptFileName: 'audit_invoice_q4.pdf',
        approvedBy: 'Approved by Treasurer',
      ),
      const ExpenseRecord(
        id: 'exp-104',
        category: ExpenseCategory.events,
        amount: 4200,
        dateLabel: '18 Dec 2026',
        description: 'Festival circle refreshments & decor',
        approvedBy: 'Approved by 6 members',
      ),
    ];
  }

  Future<void> _showAddExpenseDialog() async {
    final created = await showDialog<ExpenseRecord>(
      context: context,
      builder: (context) => _AddExpenseDialog(nextIndex: _expenses.length + 101),
    );
    if (created == null || !mounted) return;
    setState(() {
      _expenses.insert(0, created);
      _categoryFilter = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added expense "${created.description}" (${formatInr(created.amount)})'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  void _attachReceipt(String expenseId, String fileName) {
    final idx = _expenses.indexWhere((e) => e.id == expenseId);
    if (idx < 0) return;
    setState(() {
      _expenses[idx] = _expenses[idx].copyWith(receiptFileName: fileName);
    });
  }

  Future<void> _showExpenseDetail(ExpenseRecord expense) async {
    var currentReceipt = expense.receiptFileName;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FundoraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(expense.category.icon, color: expense.category.color),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Expense Details & Receipt',
                      style: TextStyle(
                        color: FundoraColors.royalPurple,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: FundoraColors.purpleOutline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatInr(-expense.amount, showSign: true),
                      style: const TextStyle(
                        color: FundoraColors.coral,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Divider(height: 20),
                    _DetailRow('Category', expense.category.label),
                    _DetailRow('Date', expense.dateLabel),
                    _DetailRow('Description', expense.description),
                    _DetailRow('Approval', expense.approvedBy),
                    _DetailRow(
                      'Receipt',
                      (currentReceipt != null && currentReceipt!.isNotEmpty)
                          ? currentReceipt!
                          : 'No receipt uploaded',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () {
                  final fileName =
                      'receipt_${expense.id}_${expense.category.label.toLowerCase()}.pdf';
                  setSheetState(() => currentReceipt = fileName);
                  _attachReceipt(expense.id, fileName);
                },
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: Text(
                  (currentReceipt != null && currentReceipt!.isNotEmpty)
                      ? 'Replace Receipt'
                      : 'Upload Receipt',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _topCategoryLabel() {
    if (_expenses.isEmpty) return '—';
    final totals = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key.label;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalAmount = _expenses.fold<double>(0, (s, e) => s + e.amount);
    final receiptsCount = _expenses.where((e) => e.hasReceipt).length;

    final query = _searchQuery.trim().toLowerCase();
    final filtered = _expenses.where((e) {
      final matchesCat = _categoryFilter == null || e.category == _categoryFilter;
      final matchesQuery = query.isEmpty ||
          e.description.toLowerCase().contains(query) ||
          e.category.label.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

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
                      'Expense Management',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Track categorized expenses, upload receipts, and review history.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: _showAddExpenseDialog,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Expense'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ExpenseKpiBox(
                  width: kpiW,
                  label: 'Total Expenses',
                  value: formatInr(totalAmount),
                  color: FundoraColors.coral,
                ),
                _ExpenseKpiBox(
                  width: kpiW,
                  label: 'Expense Entries',
                  value: '${_expenses.length}',
                  color: FundoraColors.royalPurple,
                ),
                _ExpenseKpiBox(
                  width: kpiW,
                  label: 'Top Category',
                  value: _topCategoryLabel(),
                  color: FundoraColors.lavender,
                ),
                _ExpenseKpiBox(
                  width: kpiW,
                  label: 'Receipts Uploaded',
                  value: '$receiptsCount / ${_expenses.length}',
                  color: FundoraColors.royalPurple,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: isTablet ? 280 : double.infinity,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search description or category...',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _categoryFilter == null,
                      onSelected: (_) => setState(() => _categoryFilter = null),
                    ),
                    for (final cat in ExpenseCategory.values)
                      ChoiceChip(
                        label: Text(cat.label),
                        selected: _categoryFilter == cat,
                        onSelected: (_) => setState(() => _categoryFilter = cat),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            filtered[i].category.color.withValues(alpha: 0.14),
                        child: Icon(
                          filtered[i].category.icon,
                          color: filtered[i].category.color,
                          size: 20,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              filtered[i].description,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            formatInr(-filtered[i].amount, showSign: true),
                            style: const TextStyle(
                              color: FundoraColors.coral,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${filtered[i].category.label} · ${filtered[i].dateLabel}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: filtered[i].hasReceipt
                                    ? FundoraColors.lavenderTint
                                    : FundoraColors.coralTint,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    filtered[i].hasReceipt
                                        ? Icons.attach_file
                                        : Icons.upload_file_outlined,
                                    size: 12,
                                    color: filtered[i].hasReceipt
                                        ? FundoraColors.royalPurple
                                        : FundoraColors.coral,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    filtered[i].hasReceipt
                                        ? filtered[i].receiptFileName!
                                        : 'No receipt',
                                    style: TextStyle(
                                      color: filtered[i].hasReceipt
                                          ? FundoraColors.royalPurple
                                          : FundoraColors.coral,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: () => _showExpenseDetail(filtered[i]),
                    ),
                    if (i < filtered.length - 1) const Divider(height: 1),
                  ],
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No expenses match the current filter.',
                        style: TextStyle(color: FundoraColors.textMuted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExpenseKpiBox extends StatelessWidget {
  const _ExpenseKpiBox({
    required this.width,
    required this.label,
    required this.value,
    required this.color,
  });

  final double width;
  final String label;
  final String value;
  final Color color;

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
                  color: color,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: FundoraColors.textMuted,
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: FundoraColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddExpenseDialog extends StatefulWidget {
  const _AddExpenseDialog({required this.nextIndex});

  final int nextIndex;

  @override
  State<_AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<_AddExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '31 Dec 2026');
  final _descCtrl = TextEditingController();
  final _receiptCtrl = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.venue;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _dateCtrl.dispose();
    _descCtrl.dispose();
    _receiptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Add Expense',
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<ExpenseCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final cat in ExpenseCategory.values)
                    DropdownMenuItem(value: cat, child: Text(cat.label)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 10),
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
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: '31 Dec 2026',
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter expense date' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Sound system rental for meetup',
                ),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'Enter a short description'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _receiptCtrl,
                decoration: const InputDecoration(
                  labelText: 'Receipt File',
                  hintText: 'receipt_sound_dec.pdf',
                  prefixIcon: Icon(Icons.upload_file_outlined),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _receiptCtrl.text =
                          'receipt_exp_${widget.nextIndex}.pdf';
                    });
                  },
                  icon: const Icon(Icons.attach_file, size: 16),
                  label: const Text('Attach Receipt'),
                ),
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
            final receipt = _receiptCtrl.text.trim();
            Navigator.of(context).pop(
              ExpenseRecord(
                id: 'exp-${widget.nextIndex}',
                category: _category,
                amount: double.parse(_amountCtrl.text.trim()),
                dateLabel: _dateCtrl.text.trim(),
                description: _descCtrl.text.trim(),
                receiptFileName: receipt.isEmpty ? null : receipt,
                approvedBy: 'Pending Treasurer Approval',
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
