import 'package:material_ui/material_ui.dart';

enum FundTransactionType {
  deposit,
  allocation,
  expense;

  String get label => switch (this) {
        FundTransactionType.deposit => 'Deposit',
        FundTransactionType.allocation => 'Allocation',
        FundTransactionType.expense => 'Expense',
      };

  IconData get icon => switch (this) {
        FundTransactionType.deposit => Icons.arrow_downward_rounded,
        FundTransactionType.allocation => Icons.pie_chart_outline,
        FundTransactionType.expense => Icons.arrow_upward_rounded,
      };
}

class FundTransaction {
  const FundTransaction({
    required this.id,
    required this.title,
    required this.member,
    required this.dateLabel,
    required this.amount,
    required this.type,
  });

  final String id;
  final String title;
  final String member;
  final String dateLabel;
  final double amount;
  final FundTransactionType type;
}

class FundPool {
  const FundPool({
    required this.id,
    required this.name,
    required this.category,
    required this.targetAmount,
    required this.currentBalance,
    required this.allocatedAmount,
    required this.accent,
    required this.transactions,
  });

  final String id;
  final String name;
  final String category;
  final double targetAmount;
  final double currentBalance;
  final double allocatedAmount;
  final Color accent;
  final List<FundTransaction> transactions;

  double get unallocatedBalance =>
      (currentBalance - allocatedAmount).clamp(0.0, double.infinity);

  double get progress =>
      targetAmount <= 0 ? 0 : (currentBalance / targetAmount).clamp(0.0, 1.0);

  double get allocationRatio => currentBalance <= 0
      ? 0
      : (allocatedAmount / currentBalance).clamp(0.0, 1.0);

  FundPool copyWith({
    double? currentBalance,
    double? allocatedAmount,
    List<FundTransaction>? transactions,
  }) {
    return FundPool(
      id: id,
      name: name,
      category: category,
      targetAmount: targetAmount,
      currentBalance: currentBalance ?? this.currentBalance,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      accent: accent,
      transactions: transactions ?? this.transactions,
    );
  }
}
