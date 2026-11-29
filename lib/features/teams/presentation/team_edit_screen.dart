import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/country_service.dart';
import '../../../l10n/app_localizations.dart';
import '../data/team_repository.dart';
import '../domain/team.dart';
import '../domain/training_time.dart';
import '../domain/team_member.dart';
import '../domain/team_message.dart';

class TeamEditScreen extends ConsumerStatefulWidget {
  const TeamEditScreen({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamEditScreen> createState() => _TeamEditScreenState();
}

class _TeamEditScreenState extends ConsumerState<TeamEditScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Team info controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  String _organizationType = Team.supportedOrganizationTypes.first;
  String _visibility = Team.supportedVisibilities.first;
  bool _recruitingEnabled = false;

  // Loading states
  bool _isLoadingTeam = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  Team? _loadedTeam;

  // Current user
  String? _currentUserId;
  TeamMember? _currentUserMember;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadTeam();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _loadTeam() async {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      context.go('/login?redirect=/teams/${widget.teamId}');
      return;
    }

    setState(() {
      _isLoadingTeam = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(teamRepositoryProvider);
      final team = await repository.fetchOwnedTeam(
        teamId: widget.teamId,
        ownerUid: user.uid,
      );

      if (!mounted) return;

      if (team == null) {
        setState(() => _errorMessage = l10n.teamNotFoundError);
        return;
      }

      _loadedTeam = team;
      _nameController.text = team.name;
      _descriptionController.text = team.description;
      _cityController.text = team.city;
      _countryController.text = team.countryCode;
      _organizationType = team.organizationType;
      _visibility = team.visibility;
      _recruitingEnabled = team.recruitingEnabled;

      // Fetch current user's member role
      final member = await repository.fetchMember(widget.teamId, user.uid);
      if (mounted) {
        setState(() => _currentUserMember = member);
      }
    } on FirebaseException catch (error) {
      setState(() {
        _errorMessage = _messageForFirestoreError(error, l10n);
      });
    } catch (_) {
      setState(() => _errorMessage = l10n.teamNotFoundError);
    } finally {
      if (mounted) {
        setState(() => _isLoadingTeam = false);
      }
    }
  }

  Future<void> _submitTeamInfo() async {
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (Firebase.apps.isEmpty) {
      setState(() => _errorMessage = l10n.teamCreateError);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      context.go('/login?redirect=/teams/${widget.teamId}');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(teamRepositoryProvider);
      final team = Team(
        id: widget.teamId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        city: _cityController.text.trim(),
        countryCode: _countryController.text.trim().toUpperCase(),
        organizationType: _organizationType,
        visibility: _visibility,
        recruitingEnabled: _recruitingEnabled,
        status: _loadedTeam?.status ?? 'active',
        createdBy: _loadedTeam?.createdBy ?? user.uid,
        createdAt: _loadedTeam?.createdAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      );

      team.validate();

      final savedTeam = await repository.updateTeam(
        ownerUid: user.uid,
        teamId: widget.teamId,
        team: team,
      );

      if (!mounted) return;

      _loadedTeam = savedTeam;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teamUpdateSuccessMessage(savedTeam.name))),
      );
    } on FirebaseException catch (error) {
      setState(() {
        _errorMessage = _messageForFirestoreError(error, l10n);
      });
    } on StateError catch (error) {
      setState(() => _errorMessage = error.message);
    } on ArgumentError catch (error) {
      setState(() => _errorMessage = error.message);
    } catch (_) {
      setState(() => _errorMessage = l10n.teamUpdateError);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _messageForFirestoreError(
    FirebaseException error,
    AppLocalizations l10n,
  ) {
    if (error.code == 'permission-denied') {
      return l10n.teamUpdatePermissionError;
    }
    if (error.code == 'unavailable') {
      return l10n.teamUpdateNetworkError;
    }
    return l10n.teamUpdateError;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoadingTeam) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editTeamTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null && _loadedTeam == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editTeamTitle)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadTeam,
                child: Text(l10n.retryAction),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_loadedTeam?.name ?? l10n.editTeamTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.teamTabInfo),
            Tab(text: l10n.teamTabTraining),
            Tab(text: l10n.teamTabMembers),
            Tab(text: l10n.teamTabMessages),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInfoTab(),
          _buildTrainingTab(),
          _buildMembersTab(),
          _buildMessagesTab(),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.teamInfoTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('team_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                maxLength: Team.maxNameLength,
                decoration: InputDecoration(
                  labelText: l10n.teamNameLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.length < 2) {
                    return l10n.teamNameValidationMessage;
                  }
                  if (text.length > Team.maxNameLength) {
                    return l10n.teamNameLengthMessage;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('team_description_field'),
                controller: _descriptionController,
                maxLines: 4,
                maxLength: Team.maxDescriptionLength,
                decoration: InputDecoration(
                  labelText: l10n.teamDescriptionLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.length > Team.maxDescriptionLength) {
                    return l10n.teamDescriptionValidationMessage;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('team_city_field'),
                controller: _cityController,
                textCapitalization: TextCapitalization.words,
                maxLength: Team.maxCityLength,
                decoration: InputDecoration(
                  labelText: l10n.cityLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Country>>(
                future: CountryService().loadCountries(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return Text('Error loading countries: ${snapshot.error}');
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No countries found');
                  }
                  final countries = snapshot.data!;
                  final locale = Localizations.localeOf(context).languageCode;
                  countries.sort((a, b) => a.getLocalizedName(locale)
                      .compareTo(b.getLocalizedName(locale)));

                  return DropdownSearch<String>(
                    key: const ValueKey('team_country_field'),
                    items: countries.map((c) => c.alpha2).toList(),
                    selectedItem: _countryController.text.trim().isNotEmpty
                        ? _countryController.text.trim().toUpperCase()
                        : null,
                    itemAsString: (item) =>
                        CountryService().getLocalizedName(item, locale),
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        labelText: l10n.countryCodeLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        decoration: InputDecoration(
                          hintText: 'Search country...',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      itemBuilder: (context, item, isSelected) {
                        final country = countries
                            .firstWhere((c) => c.alpha2 == item);
                        return ListTile(
                          title: Text(country.getLocalizedName(locale)),
                          selected: isSelected,
                        );
                      },
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        _countryController.text = value.toUpperCase();
                      }
                    },
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) {
                        return l10n.countryCodeValidationMessage;
                      }
                      if (text.length != 2) {
                        return l10n.countryCodeValidationMessage;
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const ValueKey('team_organization_type_field'),
                initialValue: _organizationType,
                items: Team.supportedOrganizationTypes
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _organizationType = value);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.teamOrganizationTypeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const ValueKey('team_visibility_field'),
                initialValue: _visibility,
                items: Team.supportedVisibilities
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(
                          value == 'public'
                              ? l10n.teamVisibilityPublic
                              : l10n.teamVisibilityPrivate,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _visibility = value);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.teamVisibilityLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile.adaptive(
                key: const ValueKey('team_recruiting_field'),
                value: _recruitingEnabled,
                onChanged: (value) {
                  setState(() => _recruitingEnabled = value);
                },
                title: Text(l10n.teamRecruitingFieldLabel),
                subtitle: Text(
                  _recruitingEnabled
                      ? l10n.teamRecruitingOpen
                      : l10n.teamRecruitingClosed,
                ),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submitTeamInfo,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isSubmitting ? l10n.loading : l10n.saveTeamAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrainingTab() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(l10n.teamTrainingTitle, style: theme.textTheme.titleLarge),
              const Spacer(),
              if (_canManageTrainings())
                FilledButton.icon(
                  onPressed: _showAddTrainingDialog,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.teamTrainingAddAction),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<TrainingTime>>(
            stream: ref
                .read(teamRepositoryProvider)
                .watchTrainingTimes(widget.teamId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final trainingTimes = snapshot.data ?? const <TrainingTime>[];

              if (trainingTimes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 64,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.teamTrainingEmptyState),
                      if (_canManageTrainings()) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _showAddTrainingDialog,
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.teamTrainingAddAction),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: trainingTimes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final training = trainingTimes[index];
                  return _TrainingTimeCard(
                    training: training,
                    locale: Localizations.localeOf(context).languageCode,
                    canEdit: _canManageTrainings(),
                    onEdit: () => _showEditTrainingDialog(training),
                    onDelete: () => _deleteTraining(training.id),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMembersTab() {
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
              if (_canManageMembers())
                FilledButton.icon(
                  onPressed: _showAddMemberDialog,
                  icon: const Icon(Icons.person_add_rounded),
                  label: Text(l10n.teamMemberAddAction),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<TeamMember>>(
            stream: ref.read(teamRepositoryProvider).watchMembers(widget.teamId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final members = snapshot.data ?? const <TeamMember>[];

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

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: members.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final member = members[index];
                  return _MemberCard(
                    member: member,
                    currentUserId: _currentUserId,
                    currentUserRole: _currentUserMember?.role,
                    onRoleChange: (newRole) => _updateMemberRole(member, newRole),
                    onRemove: () => _removeMember(member.id),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMessagesTab() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final messageController = TextEditingController();

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<TeamMessage>>(
            stream: ref
                .read(teamRepositoryProvider)
                .watchMessages(widget.teamId, limit: 100),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final messages = snapshot.data ?? const <TeamMessage>[];

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return _MessageCard(
                    message: message,
                    isOwn: message.authorId == _currentUserId,
                    onEdit: () => _showEditMessageDialog(message),
                    onDelete: () => _deleteMessage(message.id),
                  );
                },
              );
            },
          ),
        ),
        if (_canPostMessages())
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: l10n.teamMessagePlaceholder,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(messageController),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _sendMessage(messageController),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _sendMessage(TextEditingController controller) {
    final content = controller.text.trim();
    if (content.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    controller.clear();

    ref.read(teamRepositoryProvider).sendMessage(
      teamId: widget.teamId,
      message: TeamMessage(
        id: '',
        teamId: widget.teamId,
        authorId: user.uid,
        authorName: user.displayName ?? 'Unknown',
        authorAvatarUrl: user.photoURL ?? '',
        content: content,
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      ),
    ).catchError((error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $error')),
        );
      }
      throw error;
    });
  }

  bool _canManageTrainings() =>
      _currentUserMember?.canManageTrainings == true;

  bool _canManageMembers() =>
      _currentUserMember?.canManageMembers == true;

  bool _canPostMessages() =>
      _currentUserMember?.canPostMessages == true;

  // Training Time dialogs
  void _showAddTrainingDialog() => _showTrainingDialog();

  void _showEditTrainingDialog(TrainingTime training) =>
      _showTrainingDialog(training: training);

  void _showTrainingDialog({TrainingTime? training}) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = training != null;

    final dayController = TextEditingController(
      text: training != null
          ? training.dayOfWeek.toString()
          : '1',
    );
    TimeOfDay startTime = training?.startTime ?? const TimeOfDay(hour: 18, minute: 0);
    TimeOfDay endTime = training?.endTime ?? const TimeOfDay(hour: 20, minute: 0);
    final locationController = TextEditingController(text: training?.location ?? '');
    final notesController = TextEditingController(text: training?.notes ?? '');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? l10n.teamTrainingEditTitle : l10n.teamTrainingAddTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: int.parse(dayController.text),
                  items: List.generate(7, (i) => i + 1)
                      .map((day) => DropdownMenuItem(
                            value: day,
                            child: Text(_getDayName(day)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) dayController.text = value.toString();
                  },
                  decoration: InputDecoration(labelText: l10n.teamTrainingDayLabel),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: startTime,
                          );
                          if (time != null) {
                            setDialogState(() => startTime = time);
                          }
                        },
                        child: Text(startTime.format(context)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.teamTrainingToLabel),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: endTime,
                          );
                          if (time != null) {
                            setDialogState(() => endTime = time);
                          }
                        },
                        child: Text(endTime.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(labelText: l10n.teamTrainingLocationLabel),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: InputDecoration(labelText: l10n.teamTrainingNotesLabel),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () {
                final newTraining = TrainingTime(
                  id: training?.id ?? '',
                  teamId: widget.teamId,
                  dayOfWeek: int.parse(dayController.text),
                  startTime: startTime,
                  endTime: endTime,
                  location: locationController.text.trim(),
                  notes: notesController.text.trim(),
                  createdAt: training?.createdAt ?? DateTime.now().toUtc(),
                  updatedAt: DateTime.now().toUtc(),
                );

                if (isEditing) {
                  ref
                      .read(teamRepositoryProvider)
                      .updateTrainingTime(teamId: widget.teamId, trainingTime: newTraining);
                } else {
                  ref
                      .read(teamRepositoryProvider)
                      .createTrainingTime(teamId: widget.teamId, trainingTime: newTraining);
                }
                Navigator.pop(context);
              },
              child: Text(l10n.saveAction),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteTraining(String trainingId) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamTrainingDeleteTitle),
        content: Text(l10n.teamTrainingDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              ref
                  .read(teamRepositoryProvider)
                  .deleteTrainingTime(teamId: widget.teamId, trainingTimeId: trainingId);
              Navigator.pop(context);
            },
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
  }

  // Member dialogs
  void _showAddMemberDialog() {
    final l10n = AppLocalizations.of(context)!;
    final emailController = TextEditingController();
    TeamMemberRole selectedRole = TeamMemberRole.player;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamMemberAddTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: l10n.teamMemberEmailLabel),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TeamMemberRole>(
              value: selectedRole,
              items: TeamMemberRole.values
                  .map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role.getDisplayName(
                            Localizations.localeOf(context).languageCode)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) selectedRole = value;
              },
              decoration: InputDecoration(labelText: l10n.teamMemberRoleLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty) return;

              // In a real app, you'd look up the user by email
              // For now, we'll just show a message
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Member invitation not implemented yet')),
              );
            },
            child: Text(l10n.inviteAction),
          ),
        ],
      ),
    );
  }

  void _updateMemberRole(TeamMember member, TeamMemberRole newRole) {
    ref.read(teamRepositoryProvider).updateMember(
      teamId: widget.teamId,
      member: member.copyWith(role: newRole, updatedAt: DateTime.now().toUtc()),
    );
  }

  void _removeMember(String memberId) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamMemberRemoveTitle),
        content: Text(l10n.teamMemberRemoveContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              ref.read(teamRepositoryProvider).removeMember(
                teamId: widget.teamId,
                memberId: memberId,
              );
              Navigator.pop(context);
            },
            child: Text(l10n.removeAction),
          ),
        ],
      ),
    );
  }

  void _showEditMessageDialog(TeamMessage message) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: message.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamMessageEditTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.teamMessageEditLabel),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              final content = controller.text.trim();
              if (content.isNotEmpty) {
                ref.read(teamRepositoryProvider).updateMessage(
                  teamId: widget.teamId,
                  message: message.copyWith(content: content),
                );
              }
              Navigator.pop(context);
            },
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
  }

  void _deleteMessage(String messageId) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.teamMessageDeleteTitle),
        content: Text(l10n.teamMessageDeleteContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              ref.read(teamRepositoryProvider).deleteMessage(
                teamId: widget.teamId,
                messageId: messageId,
              );
              Navigator.pop(context);
            },
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
  }

  String _getDayName(int day) {
    final locale = Localizations.localeOf(context).languageCode;
    const Map<int, String> dayNamesEn = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };
    const Map<int, String> dayNamesDe = {
      1: 'Montag',
      2: 'Dienstag',
      3: 'Mittwoch',
      4: 'Donnerstag',
      5: 'Freitag',
      6: 'Samstag',
      7: 'Sonntag',
    };
    return locale == 'de' ? dayNamesDe[day]! : dayNamesEn[day]!;
  }
}

class _TrainingTimeCard extends StatelessWidget {
  const _TrainingTimeCard({
    required this.training,
    required this.locale,
    required this.canEdit,
    required this.onEdit,
    required this.onDelete,
  });

  final TrainingTime training;
  final String locale;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.schedule_rounded),
        title: Text(training.getDayName(locale)),
        subtitle: Text(
          '${training.startTimeString} - ${training.endTimeString} • ${training.location}',
        ),
        trailing: canEdit
            ? PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                  PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
                ],
              )
            : null,
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.currentUserId,
    required this.currentUserRole,
    required this.onRoleChange,
    required this.onRemove,
  });

  final TeamMember member;
  final String? currentUserId;
  final TeamMemberRole? currentUserRole;
  final void Function(TeamMemberRole) onRoleChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isCurrentUser = member.userId == currentUserId;
    final canEditRole = currentUserRole != null &&
        (currentUserRole == TeamMemberRole.admin ||
            currentUserRole == TeamMemberRole.coach) &&
        !isCurrentUser;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: member.avatarPhotoUrl.isNotEmpty
              ? NetworkImage(member.avatarPhotoUrl)
              : null,
          child: member.avatarPhotoUrl.isEmpty
              ? Text(member.displayName.isNotEmpty
                  ? member.displayName[0].toUpperCase()
                  : '?')
              : null,
        ),
        title: Text(member.displayName),
        subtitle: Text(member.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<TeamMemberRole>(
              value: member.role,
              items: TeamMemberRole.values
                  .map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role.getDisplayName(l10n.localeName)),
                      ))
                  .toList(),
              onChanged: canEditRole ? (value) {
                if (value != null) onRoleChange(value);
              } : null,
              underline: const SizedBox(),
            ),
            if (canEditRole && !isCurrentUser) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: theme.colorScheme.error,
                onPressed: onRemove,
                tooltip: l10n.teamMemberRemoveAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.message,
    required this.isOwn,
    required this.onEdit,
    required this.onDelete,
  });

  final TeamMessage message;
  final bool isOwn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isOwn
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: isOwn ? const Radius.circular(4) : const Radius.circular(16),
            bottomLeft: isOwn ? const Radius.circular(16) : const Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isOwn)
              Text(
                message.authorName,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            if (!isOwn) const SizedBox(height: 4),
            Text(message.content),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (message.isEdited) ...[
                  const SizedBox(width: 8),
                  Text(
                    l10n.teamMessageEditedLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (isOwn) ...[
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                      PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}