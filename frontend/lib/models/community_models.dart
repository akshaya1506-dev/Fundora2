import 'package:material_ui/material_ui.dart';

import '../theme/fundora_theme.dart';

enum CommunityRole {
  administrator,
  treasurer,
  member;

  String get label => switch (this) {
        CommunityRole.administrator => 'Administrator',
        CommunityRole.treasurer => 'Treasurer',
        CommunityRole.member => 'Member',
      };

  IconData get icon => switch (this) {
        CommunityRole.administrator => Icons.admin_panel_settings_outlined,
        CommunityRole.treasurer => Icons.account_balance_wallet_outlined,
        CommunityRole.member => Icons.person_outline,
      };

  Color get color => switch (this) {
        CommunityRole.administrator => FundoraColors.royalPurple,
        CommunityRole.treasurer => FundoraColors.coral,
        CommunityRole.member => FundoraColors.lavender,
      };

  List<String> get permissions => switch (this) {
        CommunityRole.administrator => const [
            'Manage community settings & invite codes',
            'Assign Administrator, Treasurer & Member roles',
            'Approve payouts & new join requests',
          ],
        CommunityRole.treasurer => const [
            'Record contributions & verify receipts',
            'Track expenses & prepare INR reports',
            'Review payout schedule balances',
          ],
        CommunityRole.member => const [
            'View community pool balance & activities',
            'Submit monthly contributions',
            'View member directory & personal history',
          ],
      };
}

class CommunityMember {
  const CommunityMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.totalContributed,
    required this.joinedDate,
    required this.onTimeRate,
    required this.city,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final CommunityRole role;
  final double totalContributed;
  final String joinedDate;
  final int onTimeRate;
  final String city;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  CommunityMember copyWith({CommunityRole? role}) {
    return CommunityMember(
      id: id,
      name: name,
      email: email,
      phone: phone,
      role: role ?? this.role,
      totalContributed: totalContributed,
      joinedDate: joinedDate,
      onTimeRate: onTimeRate,
      city: city,
    );
  }
}

class CommunityCircle {
  const CommunityCircle({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.description,
    required this.city,
    required this.pooledAmount,
    required this.targetPool,
    required this.members,
  });

  final String id;
  final String name;
  final String inviteCode;
  final String description;
  final String city;
  final double pooledAmount;
  final double targetPool;
  final List<CommunityMember> members;

  double get progress =>
      targetPool <= 0 ? 0 : (pooledAmount / targetPool).clamp(0.0, 1.0);

  CommunityCircle copyWith({
    List<CommunityMember>? members,
    double? pooledAmount,
  }) {
    return CommunityCircle(
      id: id,
      name: name,
      inviteCode: inviteCode,
      description: description,
      city: city,
      pooledAmount: pooledAmount ?? this.pooledAmount,
      targetPool: targetPool,
      members: members ?? this.members,
    );
  }
}
