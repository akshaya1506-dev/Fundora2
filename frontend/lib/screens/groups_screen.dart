import 'package:material_ui/material_ui.dart';

import '../models/community_models.dart';
import '../services/fundora_api_client.dart';
import '../theme/fundora_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/responsive_layout.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final List<CommunityCircle> _communities = _seedCommunities();
  String? _selectedCommunityId;
  CommunityRole? _roleFilter;

  static List<CommunityCircle> _seedCommunities() {
    return [
      const CommunityCircle(
        id: 'c1',
        name: 'Neighborhood Chit',
        inviteCode: 'FND-1024',
        description: 'Monthly community savings & rotating payout circle.',
        city: 'Bengaluru',
        pooledAmount: 96000,
        targetPool: 120000,
        members: [
          CommunityMember(
            id: 'm1',
            name: 'Asha Rao',
            email: 'asha.rao@fundora.app',
            phone: '+91 98765 43210',
            role: CommunityRole.administrator,
            totalContributed: 28000,
            joinedDate: '12 Jan 2025',
            onTimeRate: 100,
            city: 'Bengaluru',
          ),
          CommunityMember(
            id: 'm2',
            name: 'Rohan Kulkarni',
            email: 'rohan.k@fundora.app',
            phone: '+91 98450 11223',
            role: CommunityRole.treasurer,
            totalContributed: 24500,
            joinedDate: '18 Jan 2025',
            onTimeRate: 98,
            city: 'Bengaluru',
          ),
          CommunityMember(
            id: 'm3',
            name: 'Meera Nair',
            email: 'meera.nair@fundora.app',
            phone: '+91 99001 55678',
            role: CommunityRole.member,
            totalContributed: 22000,
            joinedDate: '04 Feb 2025',
            onTimeRate: 95,
            city: 'Mysuru',
          ),
          CommunityMember(
            id: 'm4',
            name: 'Vikram Patel',
            email: 'vikram.p@fundora.app',
            phone: '+91 97412 88990',
            role: CommunityRole.member,
            totalContributed: 21500,
            joinedDate: '15 Feb 2025',
            onTimeRate: 92,
            city: 'Bengaluru',
          ),
        ],
      ),
      const CommunityCircle(
        id: 'c2',
        name: 'Festival Savings Circle',
        inviteCode: 'FND-2048',
        description: 'Seasonal pooled savings for annual celebrations.',
        city: 'Pune',
        pooledAmount: 32500,
        targetPool: 50000,
        members: [
          CommunityMember(
            id: 'm5',
            name: 'Sneha Deshmukh',
            email: 'sneha.d@fundora.app',
            phone: '+91 98220 33445',
            role: CommunityRole.administrator,
            totalContributed: 14000,
            joinedDate: '03 Mar 2025',
            onTimeRate: 100,
            city: 'Pune',
          ),
          CommunityMember(
            id: 'm6',
            name: 'Karthik Iyer',
            email: 'karthik.i@fundora.app',
            phone: '+91 98802 77661',
            role: CommunityRole.treasurer,
            totalContributed: 10500,
            joinedDate: '10 Mar 2025',
            onTimeRate: 96,
            city: 'Mumbai',
          ),
          CommunityMember(
            id: 'm7',
            name: 'Priya Menon',
            email: 'priya.m@fundora.app',
            phone: '+91 96112 44321',
            role: CommunityRole.member,
            totalContributed: 8000,
            joinedDate: '21 Mar 2025',
            onTimeRate: 94,
            city: 'Pune',
          ),
        ],
      ),
      const CommunityCircle(
        id: 'c3',
        name: 'College Alumni Fund',
        inviteCode: 'FND-3096',
        description: 'Scholarship and reunion support reserve.',
        city: 'Chennai',
        pooledAmount: 20000,
        targetPool: 45000,
        members: [
          CommunityMember(
            id: 'm8',
            name: 'Arjun Subramanian',
            email: 'arjun.s@fundora.app',
            phone: '+91 98401 99887',
            role: CommunityRole.administrator,
            totalContributed: 12000,
            joinedDate: '01 May 2025',
            onTimeRate: 100,
            city: 'Chennai',
          ),
          CommunityMember(
            id: 'm9',
            name: 'Divya Krishnan',
            email: 'divya.k@fundora.app',
            phone: '+91 94440 22334',
            role: CommunityRole.member,
            totalContributed: 8000,
            joinedDate: '09 May 2025',
            onTimeRate: 97,
            city: 'Coimbatore',
          ),
        ],
      ),
    ];
  }

  CommunityCircle? get _selectedCommunity {
    if (_selectedCommunityId == null) return null;
    for (final c in _communities) {
      if (c.id == _selectedCommunityId) return c;
    }
    return null;
  }

  Future<void> _showCreateCommunityDialog() async {
    final created = await showDialog<CommunityCircle>(
      context: context,
      builder: (context) => _CreateCommunityDialog(
        nextIndex: _communities.length + 1,
      ),
    );

    if (created == null || !mounted) return;
    setState(() {
      _communities.insert(0, created);
      _selectedCommunityId = created.id;
      _roleFilter = null;
    });
    FundoraApiClient.instance.postJson('/api/communities', {
      'id': created.id,
      'name': created.name,
      'invite_code': created.inviteCode,
      'description': created.description,
      'city': created.city,
      'target_pool': created.targetPool,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Created "${created.name}" (${created.inviteCode})'),
        backgroundColor: FundoraColors.royalPurple,
      ),
    );
  }

  Future<void> _showJoinCommunityDialog() async {
    final code = await showDialog<String>(
      context: context,
      builder: (context) => const _JoinCommunityDialog(),
    );

    if (code == null || !mounted) return;

    FundoraApiClient.instance.postJson('/api/communities/join', {
      'invite_code': code,
    });

    final existingIdx = _communities.indexWhere(
      (c) => c.inviteCode.toUpperCase() == code,
    );

    if (existingIdx >= 0) {
      final target = _communities[existingIdx];
      final alreadyMember = target.members.any((m) => m.name == 'You (Joined)');
      if (!alreadyMember) {
        final updatedMembers = [
          ...target.members,
          CommunityMember(
            id: 'joined-${DateTime.now().millisecondsSinceEpoch}',
            name: 'You (Joined)',
            email: 'you@fundora.app',
            phone: '+91 98765 00001',
            role: CommunityRole.member,
            totalContributed: 0,
            joinedDate: 'Today',
            onTimeRate: 100,
            city: target.city,
          ),
        ];
        setState(() {
          _communities[existingIdx] = target.copyWith(members: updatedMembers);
          _selectedCommunityId = target.id;
          _roleFilter = null;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Joined "${target.name}" as Member'),
          backgroundColor: FundoraColors.royalPurple,
        ),
      );
    } else {
      final joined = CommunityCircle(
        id: 'c${_communities.length + 1}',
        name: 'Community $code',
        inviteCode: code,
        description: 'Joined using community invite code $code.',
        city: 'India',
        pooledAmount: 15000,
        targetPool: 60000,
        members: const [
          CommunityMember(
            id: 'admin-ext',
            name: 'Circle Lead',
            email: 'lead@fundora.app',
            phone: '+91 98000 12345',
            role: CommunityRole.administrator,
            totalContributed: 15000,
            joinedDate: '01 Jun 2025',
            onTimeRate: 100,
            city: 'India',
          ),
          CommunityMember(
            id: 'me-ext',
            name: 'You (Joined)',
            email: 'you@fundora.app',
            phone: '+91 98765 00001',
            role: CommunityRole.member,
            totalContributed: 0,
            joinedDate: 'Today',
            onTimeRate: 100,
            city: 'India',
          ),
        ],
      );
      setState(() {
        _communities.insert(0, joined);
        _selectedCommunityId = joined.id;
        _roleFilter = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Joined "${joined.name}" as Member'),
          backgroundColor: FundoraColors.royalPurple,
        ),
      );
    }
  }

  void _updateMemberRole(
    String communityId,
    String memberId,
    CommunityRole newRole,
  ) {
    final idx = _communities.indexWhere((c) => c.id == communityId);
    if (idx < 0) return;

    final circle = _communities[idx];
    final updatedMembers = circle.members
        .map((m) => m.id == memberId ? m.copyWith(role: newRole) : m)
        .toList();

    setState(() {
      _communities[idx] = circle.copyWith(members: updatedMembers);
    });
  }

  Future<void> _showMemberProfile(
    CommunityCircle community,
    CommunityMember member,
  ) async {
    var currentRole = member.role;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FundoraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: currentRole.color,
                    foregroundColor: Colors.white,
                    child: Text(
                      member.initials,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(
                            color: FundoraColors.royalPurple,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        _RoleBadge(role: currentRole),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _ProfileInfoRow(Icons.email_outlined, member.email),
              _ProfileInfoRow(Icons.phone_outlined, member.phone),
              _ProfileInfoRow(Icons.location_on_outlined, member.city),
              _ProfileInfoRow(
                Icons.savings_outlined,
                'Total Contributed: ${formatInr(member.totalContributed)} · ${member.onTimeRate}% on-time',
              ),
              _ProfileInfoRow(Icons.calendar_today_outlined, 'Joined ${member.joinedDate}'),
              const SizedBox(height: 16),
              DropdownButtonFormField<CommunityRole>(
                initialValue: currentRole,
                decoration: const InputDecoration(
                  labelText: 'Community Role',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: [
                  for (final role in CommunityRole.values)
                    DropdownMenuItem(value: role, child: Text(role.label)),
                ],
                onChanged: (role) {
                  if (role == null) return;
                  setSheetState(() => currentRole = role);
                  _updateMemberRole(community.id, member.id, role);
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Role Permissions',
                style: TextStyle(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              for (final perm in currentRole.permissions)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: FundoraColors.coral,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          perm,
                          style: const TextStyle(
                            color: FundoraColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedCommunity;
    if (selected != null) {
      return _buildCommunityDetail(context, selected);
    }
    return _buildCommunityDirectory(context);
  }

  Widget _buildCommunityDirectory(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = ResponsiveBreakpoints.gridColumns(constraints.maxWidth);
        final cardWidth = (constraints.maxWidth - 32 - (cols - 1) * 14) / cols;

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
                      'Community Management',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Create or join circles, inspect members, and manage roles.',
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
                      onPressed: _showJoinCommunityDialog,
                      icon: const Icon(Icons.group_add_outlined, size: 18),
                      label: const Text('Join Community'),
                    ),
                    FilledButton.icon(
                      onPressed: _showCreateCommunityDialog,
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Create Community'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final community in _communities)
                  SizedBox(
                    width: cols == 1 ? double.infinity : cardWidth,
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() {
                          _selectedCommunityId = community.id;
                          _roleFilter = null;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: FundoraColors.royalPurple,
                                    foregroundColor: FundoraColors.warmIvory,
                                    child: Icon(Icons.groups),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          community.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          '${community.members.length} members · ${community.city}',
                                          style: const TextStyle(
                                            color: FundoraColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      community.inviteCode,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                community.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: FundoraColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '${formatInr(community.pooledAmount)} pooled of ${formatInr(community.targetPool)}',
                                style: const TextStyle(
                                  color: FundoraColors.royalPurple,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: community.progress,
                                  minHeight: 8,
                                  backgroundColor: FundoraColors.lavenderTint,
                                  color: FundoraColors.coral,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    'View Members & Roles',
                                    style: TextStyle(
                                      color: FundoraColors.royalPurple,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward,
                                    size: 14,
                                    color: FundoraColors.royalPurple,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCommunityDetail(BuildContext context, CommunityCircle community) {
    final theme = Theme.of(context);
    final filteredMembers = _roleFilter == null
        ? community.members
        : community.members.where((m) => m.role == _roleFilter).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _selectedCommunityId = null),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('All Communities'),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      community.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.vpn_key_outlined, size: 15),
                      label: Text('Code: ${community.inviteCode}'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  community.description,
                  style: const TextStyle(color: FundoraColors.textMuted),
                ),
                const SizedBox(height: 14),
                Text(
                  '${formatInr(community.pooledAmount)} / ${formatInr(community.targetPool)}',
                  style: const TextStyle(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: community.progress,
                    minHeight: 8,
                    backgroundColor: FundoraColors.lavenderTint,
                    color: FundoraColors.coral,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              'Members (${filteredMembers.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _roleFilter == null,
                  onSelected: (_) => setState(() => _roleFilter = null),
                ),
                for (final role in CommunityRole.values)
                  ChoiceChip(
                    label: Text(role.label),
                    selected: _roleFilter == role,
                    onSelected: (_) => setState(() => _roleFilter = role),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < filteredMembers.length; i++) ...[
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: filteredMembers[i].role.color,
                    foregroundColor: Colors.white,
                    child: Text(
                      filteredMembers[i].initials,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(
                    filteredMembers[i].name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${filteredMembers[i].phone} · ${formatInr(filteredMembers[i].totalContributed)}',
                  ),
                  trailing: _RoleBadge(role: filteredMembers[i].role),
                  onTap: () => _showMemberProfile(community, filteredMembers[i]),
                ),
                if (i < filteredMembers.length - 1) const Divider(height: 1),
              ],
              if (filteredMembers.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No members match this role filter.',
                    style: TextStyle(color: FundoraColors.textMuted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final CommunityRole role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: role.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(role.icon, size: 13, color: role.color),
          const SizedBox(width: 4),
          Text(
            role.label,
            style: TextStyle(
              color: role.color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: FundoraColors.royalPurple),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: FundoraColors.textPrimary, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateCommunityDialog extends StatefulWidget {
  const _CreateCommunityDialog({required this.nextIndex});

  final int nextIndex;

  @override
  State<_CreateCommunityDialog> createState() => _CreateCommunityDialogState();
}

class _CreateCommunityDialogState extends State<_CreateCommunityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '50000');
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _targetCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Create Community',
        style: TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Community Name',
                  hintText: 'Sunrise Savings Circle',
                ),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'Enter at least 3 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(
                  labelText: 'City',
                  hintText: 'Hyderabad',
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter a city' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Pool (INR)',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Purpose of this community pool',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final id = 'c${widget.nextIndex}';
            final code = 'FND-${4000 + (widget.nextIndex - 1) * 137}';
            final target = double.parse(_targetCtrl.text.trim());
            Navigator.of(context).pop(
              CommunityCircle(
                id: id,
                name: _nameCtrl.text.trim(),
                inviteCode: code,
                description: _descCtrl.text.trim().isEmpty
                    ? 'Shared community savings pool.'
                    : _descCtrl.text.trim(),
                city: _cityCtrl.text.trim(),
                pooledAmount: 0,
                targetPool: target,
                members: [
                  CommunityMember(
                    id: 'me-$id',
                    name: 'Fundora Member',
                    email: 'member@fundora.app',
                    phone: '+91 98765 43210',
                    role: CommunityRole.administrator,
                    totalContributed: 0,
                    joinedDate: 'Today',
                    onTimeRate: 100,
                    city: _cityCtrl.text.trim(),
                  ),
                ],
              ),
            );
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _JoinCommunityDialog extends StatefulWidget {
  const _JoinCommunityDialog();

  @override
  State<_JoinCommunityDialog> createState() => _JoinCommunityDialogState();
}

class _JoinCommunityDialogState extends State<_JoinCommunityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: FundoraColors.warmIvory,
      title: const Text(
        'Join Community',
        style: TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _codeCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Invite Code',
            hintText: 'FND-1024',
            prefixIcon: Icon(Icons.vpn_key_outlined),
          ),
          validator: (v) {
            if ((v?.trim().length ?? 0) < 4) {
              return 'Enter a valid invite code';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(_codeCtrl.text.trim().toUpperCase());
          },
          child: const Text('Join'),
        ),
      ],
    );
  }
}
