import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../data/team_repository.dart';
import '../domain/team.dart';
import '../domain/training_time.dart';
import '../domain/team_member.dart';
import '../domain/team_message.dart';
import 'tabs/team_info_tab.dart';
import 'tabs/team_training_tab.dart';
import 'tabs/team_members_tab.dart';
import 'tabs/team_messages_tab.dart';

class TeamEditScreen extends ConsumerStatefulWidget {
  const TeamEditScreen({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamEditScreen> createState() => _TeamEditScreenState();
}

class _TeamEditScreenState extends ConsumerState<TeamEditScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Loading states
  bool _isLoadingTeam = true;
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
    super.dispose();
  }

  Future<void> _loadTeam() async {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;

    debugPrint('🔍 [TeamEditScreen] _loadTeam called, teamId=${widget.teamId}, user=$user');

    if (user == null) {
      debugPrint('🔍 [TeamEditScreen] No user, redirecting to login');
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
      debugPrint('🔍 [TeamEditScreen] Fetching team by ID...');
      final team = await repository.fetchTeamById(widget.teamId);
      debugPrint('🔍 [TeamEditScreen] Team fetch result: ${team?.id}');

      if (!mounted) return;

      if (team == null) {
        setState(() => _errorMessage = l10n.teamNotFoundError);
        return;
      }

      _loadedTeam = team;

      // Fetch current user's member role
      debugPrint('🔍 [TeamEditScreen] Fetching member for teamId=${widget.teamId}, userId=${user.uid}');
      final member = await repository.fetchMember(widget.teamId, user.uid);
      debugPrint('🔍 [TeamEditScreen] Member fetch result: $member');
      debugPrint('🔍 [TeamEditScreen] Member canManageTrainings: ${member?.canManageTrainings}');
      debugPrint('🔍 [TeamEditScreen] Member role: ${member?.role}');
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

  Future<void> _onTeamInfoSaved(Team savedTeam) async {
    setState(() => _loadedTeam = savedTeam);
  }

  void _onAddTraining() => _showTrainingDialog();

  void _onEditTraining(TrainingTime training) => _showTrainingDialog(training: training);

  void _onDeleteTraining(String trainingId) {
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

  void _onAddMember() => _showAddMemberDialog();

  void _onUpdateMemberRole(TeamMember member, TeamMemberRole newRole) {
    ref.read(teamRepositoryProvider).updateMember(
      teamId: widget.teamId,
      member: member.copyWith(role: newRole, updatedAt: DateTime.now().toUtc()),
    );
  }

  void _onRemoveMember(String memberId) {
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

  void _onSendMessage(String content) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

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

  void _onEditMessage(TeamMessage message) {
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

  void _onDeleteMessage(String messageId) {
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

  bool _canManageTrainings() {
    final result = _currentUserMember?.canManageTrainings == true;
    debugPrint('🔍 [TeamEditScreen] _canManageTrainings: _currentUserMember=${_currentUserMember?.role}, canManageTrainings=${_currentUserMember?.canManageTrainings}, result=$result');
    return result;
  }

  bool _canManageMembers() =>
      _currentUserMember?.canManageMembers == true;

  bool _canPostMessages() =>
      _currentUserMember?.canPostMessages == true;

  // Training Time dialogs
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
          TeamInfoTab(
            teamId: widget.teamId,
            initialTeam: _loadedTeam!,
            onSave: _onTeamInfoSaved,
          ),
          TeamTrainingTab(
            teamId: widget.teamId,
            canManageTrainings: _canManageTrainings(),
            onAddTraining: _onAddTraining,
            onEditTraining: _onEditTraining,
            onDeleteTraining: _onDeleteTraining,
          ),
          TeamMembersTab(
            teamId: widget.teamId,
            currentUserId: _currentUserId,
            currentUserRole: _currentUserMember?.role,
            canManageMembers: _canManageMembers(),
            onAddMember: _onAddMember,
            onUpdateRole: _onUpdateMemberRole,
            onRemoveMember: _onRemoveMember,
          ),
          TeamMessagesTab(
            teamId: widget.teamId,
            currentUserId: _currentUserId,
            canPostMessages: _canPostMessages(),
            onSendMessage: _onSendMessage,
            onEditMessage: _onEditMessage,
            onDeleteMessage: _onDeleteMessage,
          ),
        ],
      ),
    );
  }
}