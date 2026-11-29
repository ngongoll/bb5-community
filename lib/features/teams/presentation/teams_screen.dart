import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_providers.dart';
import '../../auth/domain/user_profile.dart';
import '../data/team_repository.dart';
import '../domain/team.dart';

class TeamsScreen extends ConsumerStatefulWidget {
  const TeamsScreen({super.key});

  @override
  ConsumerState<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends ConsumerState<TeamsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  String _searchQuery = '';
  String _cityFilter = '';
  String _countryFilter = '';

  // Streams werden gecacht und nur bei geaenderten Filtern neu erzeugt. Vorher
  // lieferte jeder build() einen neuen Stream -> neue Firestore-Listener bei
  // jedem Tastendruck und Spinner-Flackern.
  Stream<List<Team>>? _publicTeamsStream;
  String? _publicTeamsKey;
  Stream<List<Team>>? _myTeamsStream;
  String? _myTeamsUid;

  @override
  void dispose() {
    _searchController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Stream<List<Team>> _watchPublicTeams() {
    final key = '$_cityFilter|$_countryFilter|$_searchQuery';
    if (_publicTeamsStream == null || _publicTeamsKey != key) {
      _publicTeamsKey = key;
      _publicTeamsStream = ref
          .read(teamRepositoryProvider)
          .watchPublicTeams(
            city: _cityFilter,
            countryCode: _countryFilter,
            query: _searchQuery,
          );
    }
    return _publicTeamsStream!;
  }

  void _reloadStreams() {
    setState(() {
      _publicTeamsStream = null;
      _myTeamsStream = null;
    });
  }

  Stream<List<Team>> _watchMyTeams(String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return const Stream<List<Team>>.empty();
    }

    if (_myTeamsStream == null || _myTeamsUid != userId) {
      _myTeamsUid = userId;
      _myTeamsStream = ref.read(teamRepositoryProvider).watchMyTeams(userId);
    }
    return _myTeamsStream!;
  }

  Widget _buildCreateTeamButton({bool fullWidth = false, UserProfile? currentProfile}) {
    final l10n = AppLocalizations.of(context)!;
    final canCreateTeam = currentProfile?.isAtLeastTeamAdmin == true;

    if (!canCreateTeam) {
      return const SizedBox.shrink();
    }

    final button = FilledButton.icon(
      onPressed: () {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          context.go('/login?redirect=/teams/create');
          return;
        }
        context.push('/teams/create');
      },
      icon: const Icon(Icons.add_rounded),
      label: Text(l10n.createTeamAction),
    );

    if (!fullWidth) {
      return button;
    }

    return SizedBox(width: double.infinity, child: button);
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    bool compact,
    UserProfile? currentProfile,
  ) {
    final title = Text(
      l10n.teams,
      style: Theme.of(context).textTheme.headlineMedium,
    );
    final description = Text(
      l10n.teamsPageDescription,
      style: Theme.of(context).textTheme.bodyLarge,
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: 8),
          description,
          const SizedBox(height: 16),
          _buildCreateTeamButton(fullWidth: true, currentProfile: currentProfile),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 8), description],
          ),
        ),
        const SizedBox(width: 16),
        _buildCreateTeamButton(currentProfile: currentProfile),
      ],
    );
  }

  Widget _buildMyTeamsSection(
    BuildContext context,
    AppLocalizations l10n,
    User? currentUser,
    UserProfile? currentProfile,
  ) {
    final theme = Theme.of(context);

    if (currentUser == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<Team>>(
      stream: _watchMyTeams(currentUser.uid),
      builder: (context, snapshot) {
        final teams = snapshot.data ?? const <Team>[];

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.myTeamsSectionTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.myTeamsLoadError),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _reloadStreams,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.myTeamsRetryAction),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            teams.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.myTeamsSectionTitle),
                ],
              ),
            ),
          );
        }

        // Only show My Teams card if user has teams
        if (teams.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          l10n.myTeamsSectionTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _reloadStreams,
                      icon: const Icon(Icons.refresh_rounded),
                      tooltip: l10n.myTeamsRetryAction,
                    ),
                  ],
                ),
                Column(
                  children: [
                    for (var i = 0; i < teams.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 0),
                        child: TeamCard(
                          team: teams[i],
                          showOwnerBadge: true,
                          isOdd: i.isOdd,
                          onEdit: () {
                            context.push('/teams/${teams[i].id}');
                          },
                          onDelete: () async {
                            final currentTeam = teams[i];
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: Text(l10n.teamDeleteDialogTitle),
                                  content: Text(
                                    l10n.teamDeleteDialogContent(currentTeam.name),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: Text(
                                        l10n.teamDeleteCancelAction,
                                      ),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: Text(
                                        l10n.teamDeleteConfirmAction,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirmed != true) {
                              return;
                            }

                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) {
                              return;
                            }

                            try {
                              await ref
                                  .read(teamRepositoryProvider)
                                  .deleteTeam(
                                    ownerUid: user.uid,
                                    teamId: currentTeam.id,
                                  );
                            } catch (_) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.teamUpdateError)),
                              );
                            }
                          },
                          onTap: () {
                            context.push('/teams/${teams[i].id}');
                          },
                        ),
                      ),
                  ],
),
],
              ),
            ),
          );
        },
      );
  }

  Widget _buildPublicTeamsSection(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);

    return StreamBuilder<List<Team>>(
      stream: _watchPublicTeams(),
      builder: (context, snapshot) {
        final teams = snapshot.data ?? const <Team>[];

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.discoverTeamsSectionTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text('${l10n.teamLoadError}: ${snapshot.error}'),
                ],
              ),
            ),
          );
        }

        final isLoading =
            snapshot.connectionState == ConnectionState.waiting && teams.isEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.discoverTeamsSectionTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.teamSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      hintText: l10n.cityFilterHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _cityFilter = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _countryController,
                    decoration: InputDecoration(
                      hintText: l10n.countryFilterHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _countryFilter = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (teams.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.teamEmptyState),
                ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < teams.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TeamCard(
                        team: teams[i],
                        showOwnerBadge: false,
                        isOdd: i.isOdd,
                        onTap: () {
                          context.push('/teams/${teams[i].id}');
                        },
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authStateChangesProvider);
    final currentUser = authState.maybeWhen(
      data: (user) => user,
      orElse: () => FirebaseAuth.instance.currentUser,
    );
    final profileAsync = ref.watch(userProfileStreamProvider);

    if (_searchController.text != _searchQuery) {
      _searchController.value = TextEditingValue(
        text: _searchQuery,
        selection: TextSelection.collapsed(offset: _searchQuery.length),
      );
    }
    if (_cityController.text != _cityFilter) {
      _cityController.value = TextEditingValue(
        text: _cityFilter,
        selection: TextSelection.collapsed(offset: _cityFilter.length),
      );
    }
    if (_countryController.text != _countryFilter) {
      _countryController.value = TextEditingValue(
        text: _countryFilter,
        selection: TextSelection.collapsed(offset: _countryFilter.length),
      );
    }

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;

          return profileAsync.when(
            data: (currentProfile) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildHeader(context, l10n, compact, currentProfile),
                const SizedBox(height: 24),
                _buildMyTeamsSection(context, l10n, currentUser, currentProfile),
                const SizedBox(height: 24),
                _buildPublicTeamsSection(context, l10n),
              ],
            ),
            error: (_, __) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildHeader(context, l10n, compact, null),
                const SizedBox(height: 24),
                _buildMyTeamsSection(context, l10n, currentUser, null),
                const SizedBox(height: 24),
                _buildPublicTeamsSection(context, l10n),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}

class TeamCard extends StatelessWidget {
  const TeamCard({
    required this.team,
    required this.onTap,
    this.showOwnerBadge = false,
    this.onEdit,
    this.onDelete,
    this.isOdd = false,
    super.key,
  });

  final Team team;
  final bool showOwnerBadge;
  final bool isOdd;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final actionMenu = (onEdit != null || onDelete != null)
        ? PopupMenuButton<String>(
            tooltip: l10n.teamEditAction,
            onSelected: (value) {
              if (value == 'edit') {
                onEdit?.call();
              } else if (value == 'delete') {
                onDelete?.call();
              }
            },
            itemBuilder: (context) => [
              if (onEdit != null)
                PopupMenuItem(value: 'edit', child: Text(l10n.teamEditAction)),
              if (onDelete != null)
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.teamDeleteAction),
                ),
            ],
          )
        : null;

    final backgroundColor = isOdd
        ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
        : theme.colorScheme.surface;

    return Material(
      color: backgroundColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (team.logoUrl.isNotEmpty) ...[
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage: NetworkImage(team.logoUrl),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            team.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (showOwnerBadge)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Chip(
                              label: Text(l10n.teamOwnerBadge),
                              labelStyle: theme.textTheme.labelSmall,
                            ),
                          ),
                        if (team.recruitingEnabled)
                          Padding(
                            padding: EdgeInsets.only(left: showOwnerBadge ? 8 : 0),
                            child: Chip(
                              label: Text(l10n.teamRecruitingOpen),
                              labelStyle: theme.textTheme.labelSmall,
                            ),
                          ),
                        if (actionMenu != null) ...[
                          const SizedBox(width: 8),
                          actionMenu,
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [team.city, team.countryCode]
                          .where((part) => part.trim().isNotEmpty)
                          .join(', '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      team.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TeamDetailCard extends StatelessWidget {
  const TeamDetailCard({required this.team, super.key});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.teamDetailTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(team.name, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('${team.city}, ${team.countryCode}'),
            const SizedBox(height: 8),
            Text(team.organizationType),
            const SizedBox(height: 12),
            Text(team.description),
            const SizedBox(height: 12),
            Text(
              team.recruitingEnabled
                  ? l10n.teamRecruitingOpen
                  : l10n.teamRecruitingClosed,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: team.recruitingEnabled
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
