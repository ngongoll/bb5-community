import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/domain/user_profile.dart';
import '../data/community_providers.dart';
import '../domain/community.dart';

class CommunitiesScreen extends ConsumerWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final profileAsync = ref.watch(userProfileStreamProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.communitiesTitle)),
        body: Center(child: Text(l10n.notAuthenticatedError)),
      );
    }

    return profileAsync.when(
      data: (profile) => _buildContent(context, ref, l10n, profile),
      error: (_, __) => _buildContent(context, ref, l10n, null),
      loading: () => const Scaffold(
        appBar: null,
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    UserProfile? profile,
  ) {
    final canCreateCommunity = profile?.isAtLeastCommunityAdmin == true;
    final myCommunitiesAsync = ref.watch(communitiesStreamProvider);
    final publicCommunitiesAsync = ref.watch(publicCommunitiesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.communitiesTitle),
        actions: canCreateCommunity
            ? [
                IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => context.push('/communities/create'),
                  tooltip: l10n.createCommunityAction,
                ),
              ]
            : null,
      ),
      body: myCommunitiesAsync.when(
        data: (myCommunities) {
          print('=== CommunitiesScreen DEBUG ===');
          print('  myCommunities: ${myCommunities.length}');
          for (final c in myCommunities) {
            print('    ${c.id}: ${c.name} (${c.type.name}) isPublic=${c.isPublic}');
          }
          return publicCommunitiesAsync.when(
            data: (publicCommunities) {
              print('  publicCommunities: ${publicCommunities.length}');
              for (final c in publicCommunities) {
                print('    ${c.id}: ${c.name} (${c.type.name}) isPublic=${c.isPublic}');
              }
              final allCommunities = <Community>[];
              allCommunities.addAll(myCommunities);
              for (final c in publicCommunities) {
                if (!myCommunities.any((m) => m.id == c.id)) {
                  allCommunities.add(c);
                }
              }
              print('  allCommunities (combined): ${allCommunities.length}');

              if (allCommunities.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.groups_rounded,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.communitiesEmptyState),
                      const SizedBox(height: 16),
                      if (canCreateCommunity)
                        FilledButton.icon(
                          onPressed: () => context.push('/communities/create'),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.createCommunityAction),
                        ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: allCommunities.length,
                itemBuilder: (context, index) {
                  final community = allCommunities[index];
                  final isMember = myCommunities.any((m) => m.id == community.id);
                  final canEdit = profile?.isAdmin == true || 
                      (community.createdBy != null && community.createdBy == profile?.uid);
                  return _CommunityCard(
                    community: community,
                    isMember: isMember,
                    canEdit: canEdit,
                    onTap: () => context.push('/communities/${community.id}'),
                    onJoinLeave: isMember
                        ? () => _leaveCommunity(context, ref, community)
                        : () => _joinCommunity(context, ref, community),
                    onEdit: canEdit
                        ? () => context.push('/communities/${community.id}/edit')
                        : null,
                  );
                },
              );
            },
            error: (error, _) {
              print('  publicCommunities ERROR: $error');
              return Center(child: Text('Error: $error'));
            },
            loading: () {
              print('  publicCommunities LOADING');
              return const Center(child: CircularProgressIndicator());
            },
          );
        },
        error: (error, _) {
          print('  myCommunities ERROR: $error');
          return Center(child: Text('Error: $error'));
        },
        loading: () {
          print('  myCommunities LOADING');
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Future<void> _joinCommunity(
    BuildContext context,
    WidgetRef ref,
    Community community,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(communityRepositoryProvider)
          .joinCommunity(community.id, FirebaseAuth.instance.currentUser!.uid);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.joinedCommunity}: ${community.name}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.joinCommunityError}: $e')),
        );
      }
    }
  }

  Future<void> _leaveCommunity(
    BuildContext context,
    WidgetRef ref,
    Community community,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveCommunityConfirm),
        content: Text(l10n.leaveCommunityConfirmMessage(community.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.leave),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref
          .read(communityRepositoryProvider)
          .leaveCommunity(community.id, FirebaseAuth.instance.currentUser!.uid);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.leftCommunity}: ${community.name}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.leaveCommunityError}: $e')),
        );
      }
    }
  }
}

class _CommunityCard extends StatelessWidget {
  const _CommunityCard({
    required this.community,
    required this.isMember,
    required this.canEdit,
    required this.onTap,
    required this.onJoinLeave,
    required this.onEdit,
  });

  final Community community;
  final bool isMember;
  final bool canEdit;
  final VoidCallback onTap;
  final VoidCallback onJoinLeave;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CommunityTypeIcon(community: community),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          community.name,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (community.description != null &&
                            community.description!.isNotEmpty)
                          Text(
                            community.description!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _JoinLeaveIconButton(
                        isMember: isMember,
                        onPressed: onJoinLeave,
                      ),
                      if (canEdit) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded),
                          onPressed: onEdit,
                          tooltip: l10n.editAction,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _InfoChip(
                    label: community.typeLabel,
                    icon: _typeIcon(community.type),
                  ),
                  if (community.isSport && community.sport != null)
                    _InfoChip(
                      label: community.sportLabel,
                      icon: Icons.sports_baseball_rounded,
                    ),
                  if (community.isRegion)
                    _InfoChip(
                      label: community.regionLabel,
                      icon: Icons.location_on_rounded,
                    ),
                  _InfoChip(
                    label: '${community.memberCount} ${l10n.members}',
                    icon: Icons.people_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(CommunityType type) {
    switch (type) {
      case CommunityType.sport:
        return Icons.sports_baseball_rounded;
      case CommunityType.region:
        return Icons.location_on_rounded;
      case CommunityType.custom:
        return Icons.group_rounded;
    }
  }
}

class _CommunityTypeIcon extends StatelessWidget {
  const _CommunityTypeIcon({required this.community});

  final Community community;

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(community.type);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _iconForType(community.type),
        color: color,
        size: 24,
      ),
    );
  }

  Color _colorForType(CommunityType type) {
    switch (type) {
      case CommunityType.sport:
        return Colors.orange;
      case CommunityType.region:
        return Colors.green;
      case CommunityType.custom:
        return Colors.blue;
    }
  }

  IconData _iconForType(CommunityType type) {
    switch (type) {
      case CommunityType.sport:
        return Icons.sports_baseball_rounded;
      case CommunityType.region:
        return Icons.location_on_rounded;
      case CommunityType.custom:
        return Icons.group_rounded;
    }
  }
}

class _JoinLeaveIconButton extends StatelessWidget {
  const _JoinLeaveIconButton({
    required this.isMember,
    required this.onPressed,
  });

  final bool isMember;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return IconButton(
      onPressed: onPressed,
      icon: Icon(isMember ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded),
      color: isMember ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
      tooltip: isMember ? l10n.leave : l10n.join,
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(label),
      avatar: Icon(icon, size: 16),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      labelStyle: theme.textTheme.labelSmall,
    );
  }
}