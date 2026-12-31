import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum SearchEntityType {
  community,
  member,
  fund,
  contribution,
  expense;

  String get label => switch (this) {
        SearchEntityType.community => 'Communities',
        SearchEntityType.member => 'Members',
        SearchEntityType.fund => 'Funds',
        SearchEntityType.contribution => 'Contributions',
        SearchEntityType.expense => 'Expenses',
      };

  String get singularLabel => switch (this) {
        SearchEntityType.community => 'Community',
        SearchEntityType.member => 'Member',
        SearchEntityType.fund => 'Fund',
        SearchEntityType.contribution => 'Contribution',
        SearchEntityType.expense => 'Expense',
      };

  IconData get icon => switch (this) {
        SearchEntityType.community => Icons.groups_outlined,
        SearchEntityType.member => Icons.person_outline,
        SearchEntityType.fund => Icons.account_balance_wallet_outlined,
        SearchEntityType.contribution => Icons.savings_outlined,
        SearchEntityType.expense => Icons.receipt_long_outlined,
      };

  Color get color => switch (this) {
        SearchEntityType.community => FundoraColors.royalPurple,
        SearchEntityType.member => FundoraColors.lavender,
        SearchEntityType.fund => FundoraColors.royalPurple,
        SearchEntityType.contribution => FundoraColors.royalPurple,
        SearchEntityType.expense => FundoraColors.coral,
      };

  /// Target navigation index in FundoraShell.
  int get shellNavIndex => switch (this) {
        SearchEntityType.community => 1,
        SearchEntityType.member => 1,
        SearchEntityType.fund => 2,
        SearchEntityType.contribution => 3,
        SearchEntityType.expense => 4,
      };
}

enum DateRangeFilter {
  all('All Dates'),
  last7Days('Last 7 Days'),
  december2026('December 2026'),
  earlier('Earlier');

  const DateRangeFilter(this.label);
  final String label;
}

enum AmountRangePreset {
  all('All Amounts'),
  under5k('Under ₹5,000'),
  between5kAnd25k('₹5,000 – ₹25,000'),
  above25k('Above ₹25,000');

  const AmountRangePreset(this.label);
  final String label;
}

class SearchRecord {
  const SearchRecord({
    required this.id,
    required this.entityType,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.dateLabel,
    required this.date,
    required this.amount,
  });

  final String id;
  final SearchEntityType entityType;
  final String title;
  final String subtitle;
  final String category;
  final String dateLabel;
  final DateTime date;
  final double amount;
}

List<SearchRecord> buildGlobalSearchRecords() {
  return [
    // Communities
    SearchRecord(
      id: 'sc-1',
      entityType: SearchEntityType.community,
      title: 'Neighborhood Chit',
      subtitle: 'Bengaluru · 4 members · FND-1024',
      category: 'Savings',
      dateLabel: '31 Dec 2026',
      date: DateTime(2026, 12, 31),
      amount: 96000,
    ),
    SearchRecord(
      id: 'sc-2',
      entityType: SearchEntityType.community,
      title: 'Festival Savings Circle',
      subtitle: 'Pune · 3 members · FND-2048',
      category: 'Community Event',
      dateLabel: '29 Dec 2026',
      date: DateTime(2026, 12, 29),
      amount: 32500,
    ),
    SearchRecord(
      id: 'sc-3',
      entityType: SearchEntityType.community,
      title: 'College Alumni Fund',
      subtitle: 'Chennai · 2 members · FND-3096',
      category: 'Education',
      dateLabel: '18 Nov 2026',
      date: DateTime(2026, 11, 18),
      amount: 20000,
    ),
    // Members
    SearchRecord(
      id: 'sm-1',
      entityType: SearchEntityType.member,
      title: 'Asha Rao',
      subtitle: 'Administrator · Neighborhood Chit · Bengaluru',
      category: 'Administrator',
      dateLabel: '31 Dec 2026',
      date: DateTime(2026, 12, 31),
      amount: 28000,
    ),
    SearchRecord(
      id: 'sm-2',
      entityType: SearchEntityType.member,
      title: 'Rohan Kulkarni',
      subtitle: 'Treasurer · Neighborhood Chit · Bengaluru',
      category: 'Treasurer',
      dateLabel: '30 Dec 2026',
      date: DateTime(2026, 12, 30),
      amount: 24500,
    ),
    SearchRecord(
      id: 'sm-3',
      entityType: SearchEntityType.member,
      title: 'Meera Nair',
      subtitle: 'Member · Neighborhood Chit · Mysuru',
      category: 'Member',
      dateLabel: '22 Nov 2026',
      date: DateTime(2026, 11, 22),
      amount: 22000,
    ),
    // Funds
    SearchRecord(
      id: 'sf-1',
      entityType: SearchEntityType.fund,
      title: 'Neighborhood Chit Pool',
      subtitle: 'Target ₹1,20,000 · Allocated ₹62,000',
      category: 'Savings',
      dateLabel: '31 Dec 2026',
      date: DateTime(2026, 12, 31),
      amount: 96000,
    ),
    SearchRecord(
      id: 'sf-2',
      entityType: SearchEntityType.fund,
      title: 'Emergency Reserve Fund',
      subtitle: 'Target ₹60,000 · Allocated ₹15,000',
      category: 'Emergency',
      dateLabel: '28 Dec 2026',
      date: DateTime(2026, 12, 28),
      amount: 32500,
    ),
    SearchRecord(
      id: 'sf-3',
      entityType: SearchEntityType.fund,
      title: 'Festival Savings Pool',
      subtitle: 'Target ₹45,000 · Allocated ₹8,000',
      category: 'Community Event',
      dateLabel: '29 Dec 2026',
      date: DateTime(2026, 12, 29),
      amount: 20000,
    ),
    // Contributions
    SearchRecord(
      id: 'sct-1',
      entityType: SearchEntityType.contribution,
      title: 'Asha Rao · Neighborhood Chit',
      subtitle: 'UPI-4361982014 · Verified',
      category: 'Savings',
      dateLabel: '31 Dec 2026',
      date: DateTime(2026, 12, 31),
      amount: 5000,
    ),
    SearchRecord(
      id: 'sct-2',
      entityType: SearchEntityType.contribution,
      title: 'Sneha Deshmukh · Festival Savings Circle',
      subtitle: 'UPI-4359102248 · Verified',
      category: 'Community Event',
      dateLabel: '29 Dec 2026',
      date: DateTime(2026, 12, 29),
      amount: 2500,
    ),
    SearchRecord(
      id: 'sct-3',
      entityType: SearchEntityType.contribution,
      title: 'Vikram Patel · College Alumni Fund',
      subtitle: 'NEFT-771204998 · Rejected',
      category: 'Education',
      dateLabel: '27 Dec 2026',
      date: DateTime(2026, 12, 27),
      amount: 1200,
    ),
    // Expenses
    SearchRecord(
      id: 'sex-1',
      entityType: SearchEntityType.expense,
      title: 'Community Hall Booking for annual meetup',
      subtitle: 'Approved · receipt_hall_booking.pdf',
      category: 'Venue',
      dateLabel: '30 Dec 2026',
      date: DateTime(2026, 12, 30),
      amount: 8500,
    ),
    SearchRecord(
      id: 'sex-2',
      entityType: SearchEntityType.expense,
      title: 'Medical Aid Payout for member emergency',
      subtitle: 'Pending · hospital_bill_dec26.png',
      category: 'Medical',
      dateLabel: '28 Dec 2026',
      date: DateTime(2026, 12, 28),
      amount: 7500,
    ),
    SearchRecord(
      id: 'sex-3',
      entityType: SearchEntityType.expense,
      title: 'Quarterly Audit & Record Fee',
      subtitle: 'Approved · audit_invoice_q4.pdf',
      category: 'Audit',
      dateLabel: '22 Dec 2026',
      date: DateTime(2026, 12, 22),
      amount: 2400,
    ),
  ];
}

List<SearchRecord> filterSearchRecords(
  List<SearchRecord> records, {
  String query = '',
  SearchEntityType? entityType,
  String? category,
  DateRangeFilter dateRange = DateRangeFilter.all,
  AmountRangePreset amountPreset = AmountRangePreset.all,
  double? minAmount,
  double? maxAmount,
}) {
  final q = query.trim().toLowerCase();
  final referenceNow = DateTime(2026, 12, 31);

  return records.where((r) {
    if (entityType != null && r.entityType != entityType) return false;

    if (category != null && category.isNotEmpty && r.category != category) {
      return false;
    }

    if (q.isNotEmpty) {
      final matchesText = r.title.toLowerCase().contains(q) ||
          r.subtitle.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q);
      if (!matchesText) return false;
    }

    final matchesDate = switch (dateRange) {
      DateRangeFilter.all => true,
      DateRangeFilter.last7Days =>
        referenceNow.difference(r.date).inDays <= 7,
      DateRangeFilter.december2026 =>
        r.date.year == 2026 && r.date.month == 12,
      DateRangeFilter.earlier => r.date.isBefore(DateTime(2026, 12, 1)),
    };
    if (!matchesDate) return false;

    final matchesPreset = switch (amountPreset) {
      AmountRangePreset.all => true,
      AmountRangePreset.under5k => r.amount < 5000,
      AmountRangePreset.between5kAnd25k =>
        r.amount >= 5000 && r.amount <= 25000,
      AmountRangePreset.above25k => r.amount > 25000,
    };
    if (!matchesPreset) return false;

    if (minAmount != null && r.amount < minAmount) return false;
    if (maxAmount != null && r.amount > maxAmount) return false;

    return true;
  }).toList();
}
