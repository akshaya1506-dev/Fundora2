import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum ActivityCategory {
  fundCreation,
  contribution,
  expense,
  approval,
  accountChange;

  String get label => switch (this) {
        ActivityCategory.fundCreation => 'Fund Creation',
        ActivityCategory.contribution => 'Contributions',
        ActivityCategory.expense => 'Expenses',
        ActivityCategory.approval => 'Approvals',
        ActivityCategory.accountChange => 'Account Changes',
      };

  IconData get icon => switch (this) {
        ActivityCategory.fundCreation => Icons.account_balance_wallet_outlined,
        ActivityCategory.contribution => Icons.savings_outlined,
        ActivityCategory.expense => Icons.receipt_long_outlined,
        ActivityCategory.approval => Icons.verified_outlined,
        ActivityCategory.accountChange => Icons.manage_accounts_outlined,
      };

  Color get color => switch (this) {
        ActivityCategory.fundCreation => FundoraColors.royalPurple,
        ActivityCategory.contribution => FundoraColors.royalPurple,
        ActivityCategory.expense => FundoraColors.coral,
        ActivityCategory.approval => FundoraColors.lavender,
        ActivityCategory.accountChange => FundoraColors.royalPurple,
      };
}

class ActivityLogEntry {
  const ActivityLogEntry({
    required this.id,
    required this.category,
    required this.actionTitle,
    required this.details,
    required this.timestamp,
    required this.actorName,
    required this.actorRole,
    required this.actorEmail,
    required this.actorPhone,
    this.amountInr,
  });

  final String id;
  final ActivityCategory category;
  final String actionTitle;
  final String details;
  final String timestamp;
  final String actorName;
  final String actorRole;
  final String actorEmail;
  final String actorPhone;
  final String? amountInr;
}

class ActivityLogService extends ChangeNotifier {
  ActivityLogService._internal() : _entries = _seedEntries();

  static final ActivityLogService instance = ActivityLogService._internal();

  final List<ActivityLogEntry> _entries;

  List<ActivityLogEntry> get entries => List.unmodifiable(_entries);

  void record({
    required ActivityCategory category,
    required String actionTitle,
    required String details,
    required String actorName,
    required String actorRole,
    required String actorEmail,
    required String actorPhone,
    String? amountInr,
  }) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _entries.insert(
      0,
      ActivityLogEntry(
        id: 'act-${now.millisecondsSinceEpoch}',
        category: category,
        actionTitle: actionTitle,
        details: details,
        timestamp: '31 Dec 2026 · $hh:$mm IST',
        actorName: actorName,
        actorRole: actorRole,
        actorEmail: actorEmail,
        actorPhone: actorPhone,
        amountInr: amountInr,
      ),
    );
    notifyListeners();
  }

  static List<ActivityLogEntry> _seedEntries() {
    return [
      const ActivityLogEntry(
        id: 'act-101',
        category: ActivityCategory.fundCreation,
        actionTitle: 'Created Fund: Neighborhood Chit Pool',
        details: 'Target ₹1,20,000 · Opening balance ₹25,000',
        timestamp: '31 Dec 2026 · 14:40 IST',
        actorName: 'Asha Rao',
        actorRole: 'Administrator',
        actorEmail: 'asha.rao@fundora.app',
        actorPhone: '+91 98765 43210',
        amountInr: '₹1,20,000',
      ),
      const ActivityLogEntry(
        id: 'act-102',
        category: ActivityCategory.contribution,
        actionTitle: 'Recorded Contribution via UPI',
        details: 'Ref: UPI-4361982014 · Neighborhood Chit',
        timestamp: '31 Dec 2026 · 10:15 IST',
        actorName: 'Asha Rao',
        actorRole: 'Administrator',
        actorEmail: 'asha.rao@fundora.app',
        actorPhone: '+91 98765 43210',
        amountInr: '+₹5,000',
      ),
      const ActivityLogEntry(
        id: 'act-103',
        category: ActivityCategory.expense,
        actionTitle: 'Submitted Expense: Medical Aid Payout',
        details: 'Attached hospital_bill_dec26.png · Emergency Reserve Fund',
        timestamp: '30 Dec 2026 · 18:22 IST',
        actorName: 'Sneha Deshmukh',
        actorRole: 'Member',
        actorEmail: 'sneha.d@fundora.app',
        actorPhone: '+91 98220 33445',
        amountInr: '-₹7,500',
      ),
      const ActivityLogEntry(
        id: 'act-104',
        category: ActivityCategory.approval,
        actionTitle: 'Approved Expense: Community Hall Booking',
        details: 'Reason: Verified invoice matches budget limit.',
        timestamp: '30 Dec 2026 · 16:05 IST',
        actorName: 'Rohan Kulkarni',
        actorRole: 'Treasurer',
        actorEmail: 'rohan.k@fundora.app',
        actorPhone: '+91 98450 11223',
        amountInr: '₹8,500',
      ),
      const ActivityLogEntry(
        id: 'act-105',
        category: ActivityCategory.accountChange,
        actionTitle: 'Updated Account Password & Privacy',
        details: 'Enabled 2FA on +91 mobile and hid email in directory',
        timestamp: '29 Dec 2026 · 11:30 IST',
        actorName: 'Asha Rao',
        actorRole: 'Administrator',
        actorEmail: 'asha.rao@fundora.app',
        actorPhone: '+91 98765 43210',
      ),
    ];
  }
}
