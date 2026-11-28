import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/domain/user_profile.dart';

extension UserRoleLocalization on UserRole {
  String localizedName(AppLocalizations l10n) {
    switch (this) {
      case UserRole.user:
        return l10n.roleUser;
      case UserRole.teamAdmin:
        return l10n.roleTeamAdmin;
      case UserRole.communityAdmin:
        return l10n.roleCommunityAdmin;
      case UserRole.admin:
        return l10n.roleAdmin;
    }
  }
}

final allUsersStreamProvider = StreamProvider.autoDispose<List<UserProfile>>((ref) {
  // We need a stream - for now use periodic fetch or implement a stream in repo
  return const Stream<List<UserProfile>>.empty();
});

final usersByRoleFutureProvider = FutureProvider.family<List<UserProfile>, UserRole>((ref, role) {
  return ref.watch(userProfileRepositoryProvider).fetchUsersByRole(role);
});

class AdminManagementScreen extends ConsumerWidget {
  const AdminManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentProfile = ref.watch(currentUserProfileProvider);

    if (currentUser == null || currentProfile.asData?.value?.isAdmin != true) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminManagementTitle)),
        body: Center(child: Text(l10n.insufficientPermissions)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminManagementTitle)),
      body: DefaultTabController(
        length: UserRole.values.length,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: UserRole.values.map((role) => Tab(text: role.localizedName(l10n))).toList(),
            ),
            Expanded(
              child: TabBarView(
                children: UserRole.values.map((role) => _UsersByRoleTab(role: role)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsersByRoleTab extends ConsumerWidget {
  const _UsersByRoleTab({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final usersAsync = ref.watch(usersByRoleFutureProvider(role));

    return usersAsync.when(
      data: (users) {
        if (users.isEmpty) {
          return Center(child: Text('${l10n.noUsersWithRole} ${role.localizedName(l10n)}'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return _UserRoleTile(user: user, currentRole: role);
          },
        );
      },
      error: (error, _) => Center(child: Text('Error: $error')),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

class _UserRoleTile extends ConsumerStatefulWidget {
  const _UserRoleTile({required this.user, required this.currentRole});

  final UserProfile user;
  final UserRole currentRole;

  @override
  ConsumerState<_UserRoleTile> createState() => _UserRoleTileState();
}

class _UserRoleTileState extends ConsumerState<_UserRoleTile> {
  UserRole? _selectedRole;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.user.role;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Text(widget.user.displayName[0].toUpperCase())),
        title: Text(widget.user.displayName),
        subtitle: Text(widget.user.email),
        trailing: _isUpdating
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : PopupMenuButton<UserRole>(
                initialValue: _selectedRole,
                onSelected: _selectedRole != null ? _updateRole : null,
                itemBuilder: (context) => UserRole.values.map((role) {
                  return PopupMenuItem(
                    value: role,
                    child: Text(role.localizedName(l10n)),
                  );
                }).toList(),
                child: Chip(
                  label: Text(_selectedRole?.localizedName(l10n) ?? ''),
                  avatar: Icon(_roleIcon(_selectedRole ?? UserRole.user), size: 16),
                ),
              ),
      ),
    );
  }

  IconData _roleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.communityAdmin:
        return Icons.groups_rounded;
      case UserRole.teamAdmin:
        return Icons.sports_baseball_rounded;
      case UserRole.user:
        return Icons.person_rounded;
    }
  }

  Future<void> _updateRole(UserRole newRole) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isUpdating = true;
      _selectedRole = newRole;
    });

    try {
      await ref.read(userProfileRepositoryProvider).updateUserRole(widget.user.uid, newRole);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.roleUpdated}: ${newRole.localizedName(l10n)}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.roleUpdateError}: $e')),
        );
      }
      setState(() => _selectedRole = widget.user.role);
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }
}

// Need to add a provider for current user profile
final currentUserProfileProvider = StreamProvider.autoDispose<UserProfile?>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    return const Stream<UserProfile?>.empty();
  }
  return ref.watch(userProfileRepositoryProvider).watchProfile(user.uid);
});