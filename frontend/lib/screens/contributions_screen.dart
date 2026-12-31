import 'package:material_ui/material_ui.dart';

import '../models/contribution_models.dart';
import '../services/fundora_api_client.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/responsive_layout.dart';

class ContributionsScreen extends StatefulWidget {
  const ContributionsScreen({super.key});

  @override
  State<ContributionsScreen> createState() => _ContributionsScreenState();
}

class _ContributionsScreenState extends State<ContributionsScreen> {
  final List<ContributionRecord> _records = _seedRecords();
  VerificationStatus? _statusFilter;
  String _searchQuery = '';

  static List<ContributionRecord> _seedRecords() {
    return [
      const ContributionRecord(
        id: 'ctr-101',
        memberName: 'Asha Rao',
        communityName: 'Neighborhood Chit',
        amount: 5000,
        dateLabel: '31 Dec 2026',
        paymentReference: 'UPI-4361982014',
        receiptFileName: 'receipt_asha_dec26.pdf',
        status: VerificationStatus.verified,
        notes: 'Monthly cycle #12 contribution',
      ),
      const ContributionRecord(
        id: 'ctr-102',
        memberName: 'Rohan Kulkarni',
        communityName: 'Neighborhood Chit',
        amount: 5000,
        dateLabel: '30 Dec 2026',
        paymentReference: 'IMPS-9920148871',
        receiptFileName: 'receipt_rohan_dec26.png',
        status: VerificationStatus.pending,
        notes: 'Awaiting treasurer confirmation',
      ),
      const ContributionRecord(
        id: 'ctr-103',
        memberName: 'Sneha Deshmukh',
        communityName: 'Festival Savings Circle',
        amount: 2500,
        dateLabel: '29 Dec 2026',
        paymentReference: 'UPI-4359102248',
        receiptFileName: 'receipt_sneha_fest.pdf',
        status: VerificationStatus.verified,
      ),
      const ContributionRecord(
        id: 'ctr-104',
        memberName: 'Vikram Patel',
        communityName: 'College Alumni Fund',
        amount: 1200,
        dateLabel: '27 Dec 2026',
        paymentReference: 'NEFT-771204998',
        receiptFileName: 'receipt_vikram_neft.jpg',
        status: VerificationStatus.rejected,
        notes: 'Reference mismatch — please re-upload receipt',
      ),
    ];
  }

  Future<void> _showRecordDialog() async {
    final created = await showDialog<ContributionRecord>(
      context: context,
      builder: (context) => _RecordContributionDialog(
        nextIndex: _records.length + 101,
      ),
    );
    if (created == null || !mounted) return;
    setState(() {
      _records.insert(0, created);
      _statusFilter = null;
    });
    FundoraApiClient.instance.postJson('/api/contributions', {
      'id': created.id,
      'member_name': created.memberName,
      'community_name': created.communityName,
      'amount': created.amount,
      'date_label': created.dateLabel,
      'payment_reference': created.paymentReference,
      'receipt_file': created.receiptFileName,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Recorded ${formatInr(created.amount)} from ${created.memberName}'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  void _updateStatus(String id, VerificationStatus status) {
    final idx = _records.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    setState(() {
      _records[idx] = _records[idx].copyWith(status: status);
    });
    FundoraApiClient.instance.postJson('/api/contributions/status', {
      'id': id,
      'status': status.name,
    });
  }

  Future<void> _showReceiptSheet(ContributionRecord record) async {
    var currentStatus = record.status;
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
                  const Icon(Icons.receipt_long, color: FundoraColors.royalPurple),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Contribution Receipt',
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatInr(record.amount),
                          style: const TextStyle(
                            color: FundoraColors.royalPurple,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        _StatusBadge(status: currentStatus),
                      ],
                    ),
                    const Divider(height: 22),
                    _ReceiptRow('Member', record.memberName),
                    _ReceiptRow('Community', record.communityName),
                    _ReceiptRow('Date', record.dateLabel),
                    _ReceiptRow('Payment Ref', record.paymentReference),
                    _ReceiptRow('Receipt File', record.receiptFileName),
                    if (record.notes.isNotEmpty) _ReceiptRow('Notes', record.notes),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Update Verification Status',
                style: TextStyle(
                  color: FundoraColors.royalPurple,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in VerificationStatus.values)
                    ChoiceChip(
                      label: Text(status.label),
                      selected: currentStatus == status,
                      onSelected: (_) {
                        setSheetState(() => currentStatus = status);
                        _updateStatus(record.id, status);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalCollected = _records.fold<double>(0, (s, r) => s + r.amount);
    final verifiedAmount = _records
        .where((r) => r.status == VerificationStatus.verified)
        .fold<double>(0, (s, r) => s + r.amount);
    final pendingCount =
        _records.where((r) => r.status == VerificationStatus.pending).length;
    final rejectedCount =
        _records.where((r) => r.status == VerificationStatus.rejected).length;

    final query = _searchQuery.trim().toLowerCase();
    final filtered = _records.where((r) {
      final matchesStatus = _statusFilter == null || r.status == _statusFilter;
      final matchesQuery = query.isEmpty ||
          r.memberName.toLowerCase().contains(query) ||
          r.paymentReference.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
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
                      'Contribution Tracking',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Track member payments, references, receipts, and verification status.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: _showRecordDialog,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Record Contribution'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _KpiBox(
                  width: kpiW,
                  label: 'Total Recorded',
                  value: formatInr(totalCollected),
                  color: FundoraColors.royalPurple,
                ),
                _KpiBox(
                  width: kpiW,
                  label: 'Verified Amount',
                  value: formatInr(verifiedAmount),
                  color: FundoraColors.royalPurple,
                ),
                _KpiBox(
                  width: kpiW,
                  label: 'Pending Review',
                  value: '$pendingCount',
                  color: FundoraColors.coral,
                ),
                _KpiBox(
                  width: kpiW,
                  label: 'Rejected',
                  value: '$rejectedCount',
                  color: const Color(0xFFB3261E),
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
                      hintText: 'Search member or reference...',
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
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    for (final status in VerificationStatus.values)
                      ChoiceChip(
                        label: Text(status.label),
                        selected: _statusFilter == status,
                        onSelected: (_) => setState(() => _statusFilter = status),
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
                        backgroundColor: filtered[i].status.color.withValues(alpha: 0.14),
                        child: Icon(
                          filtered[i].status.icon,
                          color: filtered[i].status.color,
                          size: 20,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              filtered[i].memberName,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            formatInr(filtered[i].amount),
                            style: const TextStyle(
                              color: FundoraColors.royalPurple,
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
                              '${filtered[i].dateLabel} · Ref: ${filtered[i].paymentReference}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.attach_file,
                                  size: 13,
                                  color: FundoraColors.textMuted,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  filtered[i].receiptFileName,
                                  style: const TextStyle(
                                    color: FundoraColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            _StatusBadge(status: filtered[i].status),
                          ],
                        ),
                      ),
                      onTap: () => _showReceiptSheet(filtered[i]),
                    ),
                    if (i < filtered.length - 1) const Divider(height: 1),
                  ],
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No contributions match the current filter.',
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

class _KpiBox extends StatelessWidget {
  const _KpiBox({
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value);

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
            width: 96,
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

class _RecordContributionDialog extends StatefulWidget {
  const _RecordContributionDialog({required this.nextIndex});

  final int nextIndex;

  @override
  State<_RecordContributionDialog> createState() =>
      _RecordContributionDialogState();
}

class _RecordContributionDialogState extends State<_RecordContributionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _memberCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '5000');
  final _dateCtrl = TextEditingController(text: '31 Dec 2026');
  final _refCtrl = TextEditingController();
  final _receiptCtrl = TextEditingController();
  String _community = 'Neighborhood Chit';

  static const _communities = [
    'Neighborhood Chit',
    'Festival Savings Circle',
    'College Alumni Fund',
  ];

  @override
  void dispose() {
    _memberCtrl.dispose();
    _amountCtrl.dispose();
    _dateCtrl.dispose();
    _refCtrl.dispose();
    _receiptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Record Contribution',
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
                controller: _memberCtrl,
                decoration: const InputDecoration(
                  labelText: 'Member Name',
                  hintText: 'Meera Nair',
                ),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Enter member name' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _community,
                decoration: const InputDecoration(labelText: 'Community'),
                items: [
                  for (final c in _communities)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _community = value);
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
                    (v?.trim().isEmpty ?? true) ? 'Enter payment date' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _refCtrl,
                decoration: const InputDecoration(
                  labelText: 'Payment Reference',
                  hintText: 'UPI-4361982999',
                ),
                validator: (v) => (v?.trim().length ?? 0) < 4
                    ? 'Enter a valid payment reference'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _receiptCtrl,
                decoration: const InputDecoration(
                  labelText: 'Receipt File Name',
                  hintText: 'receipt_meera_dec.pdf',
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
            final receiptName = _receiptCtrl.text.trim().isEmpty
                ? 'receipt_${widget.nextIndex}.pdf'
                : _receiptCtrl.text.trim();
            Navigator.of(context).pop(
              ContributionRecord(
                id: 'ctr-${widget.nextIndex}',
                memberName: _memberCtrl.text.trim(),
                communityName: _community,
                amount: double.parse(_amountCtrl.text.trim()),
                dateLabel: _dateCtrl.text.trim(),
                paymentReference: _refCtrl.text.trim(),
                receiptFileName: receiptName,
                status: VerificationStatus.pending,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
