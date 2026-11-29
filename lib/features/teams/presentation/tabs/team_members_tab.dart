import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../data/team_repository.dart';
import '../../domain/team_member.dart';

class TeamMembersTab extends ConsumerStatefulWidget {
  const TeamMembersTab({
    super.key,
    required this.teamId,
    required this.ownerId,
    required this.currentUserId,
    required this.currentUserRole,
    required this.canManageMembers,
    required this.onAddMember,
    required this.onUpdateRole,
    required this.onRemoveMember,
  });

  final String teamId;

  /// UID des Team-Erstellers: kann weder degradiert noch entfernt werden.
  final String ownerId;
  final String? currentUserId;
  final TeamMemberRole? currentUserRole;
  final bool canManageMembers;
  final VoidCallback onAddMember;
  final void Function(TeamMember, TeamMemberRole) onUpdateRole;
  final void Function(String) onRemoveMember;

  @override
  ConsumerState<TeamMembersTab> createState() => _TeamMembersTabState();
}

class _TeamMembersTabState extends ConsumerState<TeamMembersTab> {
  late final Stream<List<TeamMember>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = ref.read(teamRepositoryProvider).watchMembers(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(l10n.teamMembersTitle, style: theme.textTheme.titleLarge),
              const Spacer(),
              if (widget.canManageMembers)
                FilledButton.icon(
                  onPressed: widget.onAddMember,
                  icon: const Icon(Icons.person_add_rounded),
                  label: Text(l10n.teamMemberAddAction),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<TeamMember>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final members = snapshot.data!;

              if (members.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_rounded,
                        size: 64,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.teamMembersEmptyState),
                    ],
                  ),
                );
              }

              final locale = Localizations.localeOf(context).languageCode;
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: members.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final member = members[index];
                  return _MemberCard(
                    member: member,
                    ownerId: widget.ownerId,
                    currentUserId: widget.currentUserId,
                    currentUserRole: widget.currentUserRole,
                    locale: locale,
                    onRoleChange: (newRole) =>
                        widget.onUpdateRole(member, newRole),
                    onRemove: () => widget.onRemoveMember(member.id),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.ownerId,
    required this.currentUserId,
    required this.currentUserRole,
    required this.locale,
    required this.onRoleChange,
    required this.onRemove,
  });

  final TeamMember member;
  final String ownerId;
  final String? currentUserId;
  final TeamMemberRole? currentUserRole;
  final String locale;
  final void Function(TeamMemberRole) onRoleChange;
  final VoidCallback onRemove;

  bool get _isOwnMember => member.userId == currentUserId;
  bool get _isTeamOwner => member.userId == ownerId;

  // Spiegelt die Firestore-Rules:
  //  - admin: alle ausser Ersteller (der bleibt admin) und sich selbst
  //  - coach: nur player/pending
  bool get _canModify {
    if (_isTeamOwner || _isOwnMember) return false;
    switch (currentUserRole) {
      case TeamMemberRole.admin:
        return true;
      case TeamMemberRole.coach:
        return member.role == TeamMemberRole.player ||
            member.role == TeamMemberRole.pending;
      default:
        return false;
    }
  }

  List<TeamMemberRole> get _selectableRoles =>
      currentUserRole == TeamMemberRole.admin
      ? TeamMemberRole.values
      : const [
          TeamMemberRole.coach,
          TeamMemberRole.player,
          TeamMemberRole.pending,
        ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: member.avatarPhotoUrl.isNotEmpty
              ? NetworkImage(member.avatarPhotoUrl)
              : null,
          child: member.avatarPhotoUrl.isEmpty
              ? Text(
                  member.displayName.isNotEmpty
                      ? member.displayName[0].toUpperCase()
                      : '?',
                )
              : null,
        ),
        title: Text(
          member.displayName.isNotEmpty ? member.displayName : member.email,
        ),
        subtitle: Text(member.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<TeamMemberRole>(
              value: member.role,
              items: [
                // aktuelle Rolle muss immer enthalten sein
                for (final role in {member.role, ..._selectableRoles})
                  DropdownMenuItem(
                    value: role,
                    child: Text(role.getDisplayName(locale)),
                  ),
              ],
              onChanged: _canModify
                  ? (value) {
                      if (value != null && value != member.role) {
                        onRoleChange(value);
                      }
                    }
                  : null,
            ),
            if (_canModify)
              IconButton(
                icon: const Icon(Icons.remove_circle_outline_rounded),
                onPressed: onRemove,
                tooltip: l10n.teamMemberRemoveAction,
              ),
          ],
        ),
      ),
    );
  }
}
