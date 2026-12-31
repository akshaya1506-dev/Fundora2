import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum FundoraNotificationType {
  contribution,
  expense,
  approval,
  rejection,
  announcement;

  String get label => switch (this) {
        FundoraNotificationType.contribution => 'Contribution',
        FundoraNotificationType.expense => 'Expense',
        FundoraNotificationType.approval => 'Approval',
        FundoraNotificationType.rejection => 'Rejection',
        FundoraNotificationType.announcement => 'Announcement',
      };

  IconData get icon => switch (this) {
        FundoraNotificationType.contribution => Icons.savings_outlined,
        FundoraNotificationType.expense => Icons.receipt_long_outlined,
        FundoraNotificationType.approval => Icons.check_circle_outline,
        FundoraNotificationType.rejection => Icons.cancel_outlined,
        FundoraNotificationType.announcement => Icons.campaign_outlined,
      };

  Color get color => switch (this) {
        FundoraNotificationType.contribution => FundoraColors.royalPurple,
        FundoraNotificationType.expense => FundoraColors.coral,
        FundoraNotificationType.approval => FundoraColors.royalPurple,
        FundoraNotificationType.rejection => const Color(0xFFB3261E),
        FundoraNotificationType.announcement => FundoraColors.lavender,
      };
}

class FundoraNotification {
  const FundoraNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.communityName,
    this.amountInr,
    this.isRead = false,
  });

  final String id;
  final FundoraNotificationType type;
  final String title;
  final String message;
  final String timestamp;
  final String communityName;
  final String? amountInr;
  final bool isRead;

  FundoraNotification copyWith({bool? isRead}) {
    return FundoraNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      timestamp: timestamp,
      communityName: communityName,
      amountInr: amountInr,
      isRead: isRead ?? this.isRead,
    );
  }
}
