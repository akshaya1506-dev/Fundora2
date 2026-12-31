import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/report_exporter.dart';
import '../widgets/responsive_layout.dart';

enum ReportPeriod {
  monthly('Monthly'),
  yearly('Yearly');

  const ReportPeriod(this.label);
  final String label;
}

enum ReportCategory {
  contributions('Contribution Report'),
  expenses('Expense Report'),
  combined('Combined Summary');

  const ReportCategory(this.label);
  final String label;
}

class _ReportEntry {
  const _ReportEntry({
    required this.date,
    required this.monthKey,
    required this.yearKey,
    required this.partyOrCategory,
    required this.community,
    required this.referenceOrDesc,
    required this.amount,
    required this.isContribution,
    required this.status,
  });

  final String date;
  final String monthKey;
  final String yearKey;
  final String partyOrCategory;
  final String community;
  final String referenceOrDesc;
  final double amount;
  final bool isContribution;
  final String status;
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.monthly;
  ReportCategory _category = ReportCategory.contributions;
  String _selectedMonth = 'December 2026';
  String _selectedYear = '2026';

  static const _months = ['December 2026', 'November 2026', 'October 2026'];
  static const _years = ['2026', '2025'];

  static const List<_ReportEntry> _entries = [
    _ReportEntry(
      date: '31 Dec 2026',
      monthKey: 'December 2026',
      yearKey: '2026',
      partyOrCategory: 'Asha Rao',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'UPI-4361982014',
      amount: 5000,
      isContribution: true,
      status: 'Verified',
    ),
    _ReportEntry(
      date: '30 Dec 2026',
      monthKey: 'December 2026',
      yearKey: '2026',
      partyOrCategory: 'Rohan Kulkarni',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'IMPS-9920148871',
      amount: 5000,
      isContribution: true,
      status: 'Pending',
    ),
    _ReportEntry(
      date: '30 Dec 2026',
      monthKey: 'December 2026',
      yearKey: '2026',
      partyOrCategory: 'Venue',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'Community Hall Booking',
      amount: 8500,
      isContribution: false,
      status: 'Approved',
    ),
    _ReportEntry(
      date: '29 Dec 2026',
      monthKey: 'December 2026',
      yearKey: '2026',
      partyOrCategory: 'Sneha Deshmukh',
      community: 'Festival Savings Circle',
      referenceOrDesc: 'UPI-4359102248',
      amount: 2500,
      isContribution: true,
      status: 'Verified',
    ),
    _ReportEntry(
      date: '28 Dec 2026',
      monthKey: 'December 2026',
      yearKey: '2026',
      partyOrCategory: 'Medical',
      community: 'Emergency Reserve Fund',
      referenceOrDesc: 'Medical Aid Payout',
      amount: 7500,
      isContribution: false,
      status: 'Pending',
    ),
    _ReportEntry(
      date: '22 Nov 2026',
      monthKey: 'November 2026',
      yearKey: '2026',
      partyOrCategory: 'Meera Nair',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'UPI-4210098871',
      amount: 34400,
      isContribution: true,
      status: 'Verified',
    ),
    _ReportEntry(
      date: '15 Nov 2026',
      monthKey: 'November 2026',
      yearKey: '2026',
      partyOrCategory: 'Audit',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'Quarterly Audit Fee',
      amount: 4100,
      isContribution: false,
      status: 'Approved',
    ),
    _ReportEntry(
      date: '18 Oct 2026',
      monthKey: 'October 2026',
      yearKey: '2026',
      partyOrCategory: 'Karthik Iyer',
      community: 'Festival Savings Circle',
      referenceOrDesc: 'NEFT-119024551',
      amount: 31200,
      isContribution: true,
      status: 'Verified',
    ),
    _ReportEntry(
      date: '10 Oct 2026',
      monthKey: 'October 2026',
      yearKey: '2026',
      partyOrCategory: 'Events',
      community: 'Festival Savings Circle',
      referenceOrDesc: 'Festival Decor & Catering',
      amount: 6800,
      isContribution: false,
      status: 'Approved',
    ),
    _ReportEntry(
      date: '19 Dec 2025',
      monthKey: 'December 2025',
      yearKey: '2025',
      partyOrCategory: 'Arjun Subramanian',
      community: 'College Alumni Fund',
      referenceOrDesc: 'UPI-3310982231',
      amount: 42000,
      isContribution: true,
      status: 'Verified',
    ),
    _ReportEntry(
      date: '12 Dec 2025',
      monthKey: 'December 2025',
      yearKey: '2025',
      partyOrCategory: 'Utilities',
      community: 'Neighborhood Chit',
      referenceOrDesc: 'Annual Ledger Printing',
      amount: 3200,
      isContribution: false,
      status: 'Approved',
    ),
  ];

  List<_ReportEntry> get _filteredRows {
    return _entries.where((e) {
      final matchesPeriod = _period == ReportPeriod.monthly
          ? e.monthKey == _selectedMonth
          : e.yearKey == _selectedYear;
      final matchesCategory = switch (_category) {
        ReportCategory.contributions => e.isContribution,
        ReportCategory.expenses => !e.isContribution,
        ReportCategory.combined => true,
      };
      return matchesPeriod && matchesCategory;
    }).toList();
  }

  String get _periodLabel => _period == ReportPeriod.monthly
      ? _selectedMonth
      : 'Annual FY $_selectedYear';

  List<String> get _headers => switch (_category) {
        ReportCategory.contributions => const [
            'Date',
            'Member',
            'Community',
            'Reference',
            'Amount (INR)',
            'Status',
          ],
        ReportCategory.expenses => const [
            'Date',
            'Category',
            'Community',
            'Description',
            'Amount (INR)',
            'Status',
          ],
        ReportCategory.combined => const [
            'Date',
            'Type / Party',
            'Community',
            'Reference / Desc',
            'Amount (INR)',
            'Status',
          ],
      };

  List<List<String>> _formatRows(List<_ReportEntry> rows) {
    return [
      for (final r in rows)
        [
          r.date,
          r.partyOrCategory,
          r.community,
          r.referenceOrDesc,
          formatInr(r.isContribution ? r.amount : -r.amount, showSign: true),
          r.status,
        ],
    ];
  }

  Future<void> _exportCsv(List<_ReportEntry> rows) async {
    final title = 'Fundora ${_category.label} - $_periodLabel';
    final csv = buildCsvReport(
      title: title,
      headers: _headers,
      rows: _formatRows(rows),
    );
    final periodSlug = (_period == ReportPeriod.monthly ? _selectedMonth : _selectedYear)
        .toLowerCase()
        .replaceAll(' ', '_');
    final fileName = 'fundora_${_category.name}_$periodSlug.csv';

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: FundoraColors.warmIvory,
        title: Text(
          'CSV Export Ready ($fileName)',
          style: const TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: FundoraColors.purpleOutline),
              ),
              child: SelectableText(
                csv,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: csv));
              if (!context.mounted) return;
              Navigator.of(context).pop();
              messenger.showSnackBar(
                SnackBar(
                  content: Text('Copied $fileName (${csv.length} chars) to clipboard'),
                  backgroundColor: FundoraColors.royalPurple,
                ),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy CSV'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(
    List<_ReportEntry> rows,
    double totalContrib,
    double totalExpense,
  ) async {
    final title = 'Fundora ${_category.label}';
    final pdfBytes = buildPdfReport(
      title: title,
      subtitle: 'Period: $_periodLabel',
      headers: _headers,
      rows: _formatRows(rows),
      summaryPairs: [
        ('Contributions', formatInr(totalContrib)),
        ('Expenses', formatInr(totalExpense)),
        ('Net Balance', formatInr(totalContrib - totalExpense)),
        ('Records', '${rows.length}'),
      ],
    );
    final periodSlug = (_period == ReportPeriod.monthly ? _selectedMonth : _selectedYear)
        .toLowerCase()
        .replaceAll(' ', '_');
    final fileName = 'fundora_${_category.name}_$periodSlug.pdf';

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: FundoraColors.warmIvory,
        title: const Text(
          'PDF Report Generated',
          style: TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'File: $fileName',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Size: ${(pdfBytes.length / 1024).toStringAsFixed(2)} KB (${pdfBytes.length} bytes)'),
            Text('Period: $_periodLabel'),
            Text('Rows included: ${rows.length}'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FundoraColors.lavenderTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.picture_as_pdf, color: FundoraColors.royalPurple),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Valid PDF 1.4 document generated and ready for download.',
                      style: TextStyle(
                        color: FundoraColors.royalPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Exported $fileName (${pdfBytes.length} bytes)'),
                  backgroundColor: FundoraColors.royalPurple,
                ),
              );
            },
            icon: const Icon(Icons.download_outlined, size: 16),
            label: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = _filteredRows;
    final totalContrib = rows
        .where((r) => r.isContribution)
        .fold<double>(0, (s, r) => s + r.amount);
    final totalExpense = rows
        .where((r) => !r.isContribution)
        .fold<double>(0, (s, r) => s + r.amount);
    final netBalance = totalContrib - totalExpense;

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
                      'Financial Reports',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Generate monthly and yearly statements with PDF & CSV export.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: FundoraColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _exportCsv(rows),
                      icon: const Icon(Icons.table_view_outlined, size: 18),
                      label: const Text('Export CSV'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _exportPdf(rows, totalContrib, totalExpense),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Export PDF'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<ReportPeriod>(
                      segments: [
                        for (final p in ReportPeriod.values)
                          ButtonSegment(value: p, label: Text(p.label)),
                      ],
                      selected: {_period},
                      onSelectionChanged: (sel) =>
                          setState(() => _period = sel.first),
                    ),
                    SizedBox(
                      width: 210,
                      child: DropdownButtonFormField<String>(
                        initialValue: _period == ReportPeriod.monthly
                            ? _selectedMonth
                            : _selectedYear,
                        isExpanded: true,
                        isDense: true,
                        decoration: InputDecoration(
                          labelText: _period == ReportPeriod.monthly
                              ? 'Select Month'
                              : 'Select Year',
                        ),
                        items: [
                          for (final item in _period == ReportPeriod.monthly
                              ? _months
                              : _years)
                            DropdownMenuItem(value: item, child: Text(item)),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            if (_period == ReportPeriod.monthly) {
                              _selectedMonth = value;
                            } else {
                              _selectedYear = value;
                            }
                          });
                        },
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final cat in ReportCategory.values)
                          ChoiceChip(
                            label: Text(cat.label),
                            selected: _category == cat,
                            onSelected: (_) => setState(() => _category = cat),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ReportKpiCard(
                  width: kpiW,
                  label: 'Report Period',
                  value: _periodLabel,
                  color: FundoraColors.royalPurple,
                ),
                _ReportKpiCard(
                  width: kpiW,
                  label: 'Contributions',
                  value: formatInr(totalContrib),
                  color: FundoraColors.royalPurple,
                ),
                _ReportKpiCard(
                  width: kpiW,
                  label: 'Expenses',
                  value: formatInr(totalExpense),
                  color: FundoraColors.coral,
                ),
                _ReportKpiCard(
                  width: kpiW,
                  label: 'Net Statement',
                  value: formatInr(netBalance, showSign: true),
                  color: FundoraColors.lavender,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_category.label} · $_periodLabel (${rows.length} entries)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No financial entries for this period.',
                          style: TextStyle(color: FundoraColors.textMuted),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            for (final h in _headers) DataColumn(label: Text(h)),
                          ],
                          rows: [
                            for (final r in rows)
                              DataRow(
                                cells: [
                                  DataCell(Text(r.date)),
                                  DataCell(Text(
                                    r.partyOrCategory,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  )),
                                  DataCell(Text(r.community)),
                                  DataCell(Text(r.referenceOrDesc)),
                                  DataCell(Text(
                                    formatInr(
                                      r.isContribution ? r.amount : -r.amount,
                                      showSign: true,
                                    ),
                                    style: TextStyle(
                                      color: r.isContribution
                                          ? FundoraColors.royalPurple
                                          : FundoraColors.coral,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )),
                                  DataCell(Text(r.status)),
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
        );
      },
    );
  }
}

class _ReportKpiCard extends StatelessWidget {
  const _ReportKpiCard({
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
                style: theme.textTheme.titleLarge?.copyWith(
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
