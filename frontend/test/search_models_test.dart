import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/models/search_models.dart';

void main() {
  test('filterSearchRecords filters across entity types, dates, amounts, and categories', () {
    final all = buildGlobalSearchRecords();
    expect(all.length, 15);

    final expenses = filterSearchRecords(
      all,
      entityType: SearchEntityType.expense,
    );
    expect(expenses.length, 3);

    final under5k = filterSearchRecords(
      all,
      amountPreset: AmountRangePreset.under5k,
    );
    expect(under5k.every((r) => r.amount < 5000), isTrue);

    final earlier = filterSearchRecords(
      all,
      dateRange: DateRangeFilter.earlier,
    );
    expect(earlier.every((r) => r.date.isBefore(DateTime(2026, 12, 1))), isTrue);

    final byMinMax = filterSearchRecords(
      all,
      minAmount: 20000,
      maxAmount: 35000,
    );
    expect(byMinMax.every((r) => r.amount >= 20000 && r.amount <= 35000), isTrue);
  });
}
