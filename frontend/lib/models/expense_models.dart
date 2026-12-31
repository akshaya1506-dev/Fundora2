import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum ExpenseApprovalStatus {
  pending,
  approved,
  rejected;

  String get label => switch (this) {
        ExpenseApprovalStatus.pending => 'Pending',
        ExpenseApprovalStatus.approved => 'Approved',
        ExpenseApprovalStatus.rejected => 'Rejected',
      };

  IconData get icon => switch (this) {
        ExpenseApprovalStatus.pending => Icons.hourglass_top_outlined,
        ExpenseApprovalStatus.approved => Icons.check_circle_outline,
        ExpenseApprovalStatus.rejected => Icons.cancel_outlined,
      };

  Color get color => switch (this) {
        ExpenseApprovalStatus.pending => FundoraColors.coral,
        ExpenseApprovalStatus.approved => FundoraColors.royalPurple,
        ExpenseApprovalStatus.rejected => const Color(0xFFB3261E),
      };
}

enum ExpenseCategory {
  venue,
  medical,
  utilities,
  events,
  audit,
  other;

  String get label => switch (this) {
        ExpenseCategory.venue => 'Venue',
        ExpenseCategory.medical => 'Medical',
        ExpenseCategory.utilities => 'Utilities',
        ExpenseCategory.events => 'Events',
        ExpenseCategory.audit => 'Audit',
        ExpenseCategory.other => 'Other',
      };

  IconData get icon => switch (this) {
        ExpenseCategory.venue => Icons.meeting_room_outlined,
        ExpenseCategory.medical => Icons.medical_services_outlined,
        ExpenseCategory.utilities => Icons.bolt_outlined,
        ExpenseCategory.events => Icons.celebration_outlined,
        ExpenseCategory.audit => Icons.fact_check_outlined,
        ExpenseCategory.other => Icons.receipt_long_outlined,
      };

  Color get color => switch (this) {
        ExpenseCategory.venue => FundoraColors.royalPurple,
        ExpenseCategory.medical => FundoraColors.coral,
        ExpenseCategory.utilities => FundoraColors.lavender,
        ExpenseCategory.events => FundoraColors.coral,
        ExpenseCategory.audit => FundoraColors.royalPurple,
        ExpenseCategory.other => FundoraColors.textMuted,
      };
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.category,
    required this.amount,
    required this.dateLabel,
    required this.description,
    this.receiptFileName,
    this.approvedBy = 'Pending review',
    this.approvalStatus = ExpenseApprovalStatus.pending,
    this.reviewReason = '',
  });

  final String id;
  final ExpenseCategory category;
  final double amount;
  final String dateLabel;
  final String description;
  final String? receiptFileName;
  final String approvedBy;
  final ExpenseApprovalStatus approvalStatus;
  final String reviewReason;

  bool get hasReceipt =>
      receiptFileName != null && receiptFileName!.trim().isNotEmpty;

  ExpenseRecord copyWith({
    String? receiptFileName,
    String? approvedBy,
    ExpenseApprovalStatus? approvalStatus,
    String? reviewReason,
  }) {
    return ExpenseRecord(
      id: id,
      category: category,
      amount: amount,
      dateLabel: dateLabel,
      description: description,
      receiptFileName: receiptFileName ?? this.receiptFileName,
      approvedBy: approvedBy ?? this.approvedBy,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      reviewReason: reviewReason ?? this.reviewReason,
    );
  }
}
