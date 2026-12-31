import 'package:material_ui/material_ui.dart';

import '../models/search_models.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    this.onNavigateToSection,
  });

  final ValueChanged<int>? onNavigateToSection;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _queryCtrl = TextEditingController();
  final _minAmountCtrl = TextEditingController();
  final _maxAmountCtrl = TextEditingController();
  late final List<SearchRecord> _allRecords;

  SearchEntityType? _entityFilter;
  String? _categoryFilter;
  DateRangeFilter _dateFilter = DateRangeFilter.all;
  AmountRangePreset _amountPreset = AmountRangePreset.all;

  @override
  void initState() {
    super.initState();
    _allRecords = buildGlobalSearchRecords();
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _minAmountCtrl.dispose();
    _maxAmountCtrl.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final set = <String>{for (final r in _allRecords) r.category};
    final list = set.toList()..sort();
    return list;
  }

  void _resetFilters() {
    setState(() {
      _queryCtrl.clear();
      _minAmountCtrl.clear();
      _maxAmountCtrl.clear();
      _entityFilter = null;
      _categoryFilter = null;
      _dateFilter = DateRangeFilter.all;
      _amountPreset = AmountRangePreset.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final minVal = double.tryParse(_minAmountCtrl.text.trim());
    final maxVal = double.tryParse(_maxAmountCtrl.text.trim());

    final results = filterSearchRecords(
      _allRecords,
      query: _queryCtrl.text,
      entityType: _entityFilter,
      category: _categoryFilter,
      dateRange: _dateFilter,
      amountPreset: _amountPreset,
      minAmount: minVal,
      maxAmount: maxVal,
    );

    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      appBar: AppBar(
        title: const Text(
          'Global Search & Filters',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: const Text(
              'Reset',
              style: TextStyle(
                color: FundoraColors.lavender,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _queryCtrl,
            decoration: InputDecoration(
              hintText: 'Search communities, members, funds, contributions, expenses...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _queryCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _queryCtrl.clear()),
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Scope',
                    style: TextStyle(
                      color: FundoraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _entityFilter == null,
                        onSelected: (_) => setState(() => _entityFilter = null),
                      ),
                      for (final type in SearchEntityType.values)
                        ChoiceChip(
                          label: Text(type.label),
                          selected: _entityFilter == type,
                          onSelected: (_) => setState(() => _entityFilter = type),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 220,
                        child: DropdownButtonFormField<String?>(
                          initialValue: _categoryFilter,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(
                            labelText: 'Category / Role',
                            prefixIcon: Icon(Icons.category_outlined, size: 18),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('All Categories'),
                            ),
                            for (final cat in _categories)
                              DropdownMenuItem<String?>(
                                value: cat,
                                child: Text(cat),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _categoryFilter = value),
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<DateRangeFilter>(
                          initialValue: _dateFilter,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(
                            labelText: 'Date Range',
                            prefixIcon: Icon(Icons.date_range_outlined, size: 18),
                          ),
                          items: [
                            for (final df in DateRangeFilter.values)
                              DropdownMenuItem(value: df, child: Text(df.label)),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _dateFilter = value);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: DropdownButtonFormField<AmountRangePreset>(
                          initialValue: _amountPreset,
                          isExpanded: true,
                          isDense: true,
                          decoration: const InputDecoration(
                            labelText: 'Amount Range',
                            prefixIcon: Icon(Icons.currency_rupee, size: 18),
                          ),
                          items: [
                            for (final preset in AmountRangePreset.values)
                              DropdownMenuItem(
                                value: preset,
                                child: Text(preset.label),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _amountPreset = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: 160,
                        child: TextField(
                          controller: _minAmountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min Amount',
                            prefixText: '₹ ',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      SizedBox(
                        width: 160,
                        child: TextField(
                          controller: _maxAmountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max Amount',
                            prefixText: '₹ ',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Results (${results.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < results.length; i++) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          results[i].entityType.color.withValues(alpha: 0.14),
                      child: Icon(
                        results[i].entityType.icon,
                        color: results[i].entityType.color,
                        size: 20,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            results[i].title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          formatInr(results[i].amount),
                          style: const TextStyle(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${results[i].subtitle} · ${results[i].dateLabel}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: FundoraColors.lavenderTint,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${results[i].entityType.singularLabel} · ${results[i].category}',
                              style: const TextStyle(
                                color: FundoraColors.royalPurple,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigateToSection
                          ?.call(results[i].entityType.shellNavIndex);
                    },
                  ),
                  if (i < results.length - 1) const Divider(height: 1),
                ],
                if (results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No records match your search and filter criteria.',
                      style: TextStyle(color: FundoraColors.textMuted),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
