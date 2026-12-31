import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum VerificationStatus {
  verified,
  pending,
  rejected;

  String get label => switch (this) {
        VerificationStatus.verified => 'Verified',
        VerificationStatus.pending => 'Pending',
        VerificationStatus.rejected => 'Rejected',
      };

  IconData get icon => switch (this) {
        VerificationStatus.verified => Icons.verified_outlined,
        VerificationStatus.pending => Icons.hourglass_top_outlined,
        VerificationStatus.rejected => Icons.cancel_outlined,
      };

  Color get color => switch (this) {
        VerificationStatus.verified => FundoraColors.royalPurple,
        VerificationStatus.pending => FundoraColors.coral,
        VerificationStatus.rejected => const Color(0xFFB3261E),
      };
}

class ContributionRecord {
  const ContributionRecord({
    required this.id,
    required this.memberName,
    required this.communityName,
    required this.amount,
    required this.dateLabel,
    required this.paymentReference,
    required this.receiptFileName,
    required this.status,
    this.notes = '',
  });

  final String id;
  final String memberName;
  final String communityName;
  final double amount;
  final String dateLabel;
  final String paymentReference;
  final String receiptFileName;
  final VerificationStatus status;
  final String notes;

  ContributionRecord copyWith({VerificationStatus? status}) {
    return ContributionRecord(
      id: id,
      memberName: memberName,
      communityName: communityName,
      amount: amount,
      dateLabel: dateLabel,
      paymentReference: paymentReference,
      receiptFileName: receiptFileName,
      status: status ?? this.status,
      notes: notes,
    );
  }
}
