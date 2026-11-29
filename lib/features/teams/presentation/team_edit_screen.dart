import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../data/team_repository.dart';
import '../domain/team.dart';
import '../domain/team_member.dart';
import '../domain/team_message.dart';
import '../domain/training_time.dart';
import 'tabs/team_info_tab.dart';
import 'tabs/team_members_tab.dart';
import 'tabs/team_messages_tab.dart';
import 'tabs/team_training_tab.dart';

class TeamEditScreen extends ConsumerStatefulWidget {
  const TeamEditScreen({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamEditScreen> createState() => _TeamEditScreenState();
}

class _TeamEditScreenState extends ConsumerState<TeamEditScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  bool _isLoadingTeam = true;
  String? _errorMessage;
  Team? _loadedTeam;

  String? _currentUserId;
  TeamMember? _currentUserMember;

  // --- Rechte -----------------------------------------------------------------

  bool get _isOwner =>
      _loadedTeam != null && _loadedTeam!.createdBy == _currentUserId;

  /// Effektive Rolle: Der Ersteller gilt immer als admin, auch wenn sein
  /// Member-Dokument (noch) fehlt.
  TeamMemberRole? get _effectiveRole =>
      _currentUserMember?.role ?? (_isOwner ? TeamMemberRole.admin : null);

  bool get _isActiveMember =>
      _effectiveRole != null && _effectiveRole != TeamMemberRole.pending;

  bool get _canManage =>
      _effectiveRole == TeamMemberRole.admin ||
      _effectiveRole == TeamMemberRole.coach;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadTeam();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Controller erst nach der Dialog-Schliessanimation freigeben. Direkt nach
  /// `await showDialog` ist der Dialog noch im Widget-Tree und nutzt sie noch.
  void _disposeLater(List<TextEditingController> controllers) {
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      for (final c in controllers) {
        c.dispose();
      }
    });
  }

  // --- Laden --------------------------------------------------------------------

  String _fallbackDisplayName(User user) {
    final name = user.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user.email ?? '';
    return email.contains('@') ? email.split('@').first : 'Unknown';
  }

  Future<void> _loadTeam() async {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      context.go('/login?redirect=/teams/${widget.teamId}');
      return;
    }
    _currentUserId = user.uid;

    setState(() {
      _isLoadingTeam = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(teamRepositoryProvider);
      final team = await repository.fetchTeamById(widget.teamId);
      if (!mounted) return;

      if (team == null) {
        setState(() => _errorMessage = l10n.teamNotFoundError);
        return;
      }

      var member = await repository.fetchMember(widget.teamId, user.uid);

      // Selbstheilung: Ersteller ohne Member-Dokument (z.B. weil das alte
      // createTeam() den zweiten Write nicht durch die Rules bekam).
      if (member == null && team.createdBy == user.uid) {
        try {
          member = await repository.ensureOwnerMember(
            team: team,
            displayName: _fallbackDisplayName(user),
            email: user.email ?? '',
            avatarPhotoUrl: user.photoURL ?? '',
          );
        } on FirebaseException catch (e) {
          debugPrint('ensureOwnerMember failed: ${e.code}');
        }
      }

      if (!mounted) return;
      setState(() {
        _loadedTeam = team;
        _currentUserMember = member;
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _messageForFirestoreError(error, l10n));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = l10n.teamNotFoundError);
    } finally {
      if (mounted) setState(() => _isLoadingTeam = false);
    }
  }

  String _messageForFirestoreError(
    FirebaseException error,
    AppLocalizations l10n,
  ) {
    if (error.code == 'permission-denied') return l10n.teamUpdatePermissionError;
    if (error.code == 'unavailable') return l10n.teamUpdateNetworkError;
    return l10n.teamUpdateError;
  }

  /// Fuehrt eine Schreiboperation aus und zeigt Fehler als SnackBar an.
  /// Vorher wurden die Futures nirgends awaited -> Fehler (z.B.
  /// permission-denied) waren unsichtbar bzw. unbehandelte Exceptions.
  Future<bool> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await action();
      return true;
    } on FirebaseException catch (error) {
      _showSnack(_messageForFirestoreError(error, l10n));
    } on ArgumentError catch (error) {
      _showSnack('${error.message}');
    } on StateError catch (error) {
      _showSnack(error.message);
    } catch (_) {
      _showSnack(l10n.teamUpdateError);
    }
    return false;
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _onTeamInfoSaved(Team savedTeam) async {
    if (mounted) setState(() => _loadedTeam = savedTeam);
  }

  // --- Training -----------------------------------------------------------------

  void _onAddTraining() => _showTrainingDialog();

  void _onEditTraining(TrainingTime training) =>
      _showTrainingDialog(training: training);

  Future<void> _onDeleteTraining(String trainingId) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await _confirm(
      title: l10n.teamTrainingDeleteTitle,
      content: l10n.teamTrainingDeleteContent,
      confirmLabel: l10n.deleteAction,
    );
    if (confirmed != true) return;

    await _run(
      () => ref
          .read(teamRepositoryProvider)
          .deleteTrainingTime(teamId: widget.teamId, trainingTimeId: trainingId),
    );
  }

  Future<bool?> _confirm({
    required String title,
    required String content,
    required String confirmLabel,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _showTrainingDialog({TrainingTime? training}) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isEditing = training != null;

    var day = training?.dayOfWeek ?? 1;
    var startTime = training?.startTime ?? const TimeOfDay(hour: 18, minute: 0);
    var endTime = training?.endTime ?? const TimeOfDay(hour: 20, minute: 0);
    final locationController = TextEditingController(text: training?.location ?? '');
    final notesController = TextEditingController(text: training?.notes ?? '');
    String? locationError;

    final result = await showDialog<TrainingTime>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            isEditing ? l10n.teamTrainingEditTitle : l10n.teamTrainingAddTitle,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: day,
                  items: [
                    for (var d = 1; d <= 7; d++)
                      DropdownMenuItem(
                        value: d,
                        child: Text(
                          locale == 'de'
                              ? TrainingTime.dayNamesDe[d]!
                              : TrainingTime.dayNamesEn[d]!,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) day = value;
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
                          if (time != null) setDialogState(() => startTime = time);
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
                          if (time != null) setDialogState(() => endTime = time);
                        },
                        child: Text(endTime.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  maxLength: 120,
                  decoration: InputDecoration(
                    labelText: l10n.teamTrainingLocationLabel,
                    errorText: locationError,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesController,
                  maxLength: 500,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.teamTrainingNotesLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () {
                // Ort ist Pflicht (min. 2 Zeichen, wie in den Rules).
                if (locationController.text.trim().length < 2) {
                  setDialogState(
                    () => locationError = l10n.teamTrainingLocationLabel,
                  );
                  return;
                }
                final now = DateTime.now().toUtc();
                Navigator.pop(
                  dialogContext,
                  TrainingTime(
                    id: training?.id ?? '',
                    teamId: widget.teamId,
                    dayOfWeek: day,
                    startTime: startTime,
                    endTime: endTime,
                    location: locationController.text.trim(),
                    notes: notesController.text.trim(),
                    createdAt: training?.createdAt ?? now,
                    updatedAt: now,
                  ),
                );
              },
              child: Text(l10n.saveAction),
            ),
          ],
        ),
      ),
    );

    _disposeLater([locationController, notesController]);
    if (result == null || !mounted) return;

    final repository = ref.read(teamRepositoryProvider);
    await _run(
      () => isEditing
          ? repository.updateTrainingTime(
              teamId: widget.teamId,
              trainingTime: result,
            )
          : repository.createTrainingTime(
              teamId: widget.teamId,
              trainingTime: result,
            ),
    );
  }

  // --- Mitglieder -----------------------------------------------------------------

  Future<void> _onAddMember() async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final emailController = TextEditingController();

    // Rules: coach darf nur player/pending anlegen, admin alle Rollen.
    final roles = _effectiveRole == TeamMemberRole.admin
        ? TeamMemberRole.values
        : const [TeamMemberRole.player, TeamMemberRole.pending];
    var selectedRole = TeamMemberRole.player;

    final result = await showDialog<({String email, TeamMemberRole role})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.teamMemberAddTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: l10n.teamMemberEmailLabel),
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TeamMemberRole>(
                initialValue: selectedRole,
                items: [
                  for (final role in roles)
                    DropdownMenuItem(
                      value: role,
                      child: Text(role.getDisplayName(locale)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => selectedRole = value);
                },
                decoration: InputDecoration(labelText: l10n.teamMemberRoleLabel),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () {
                final email = emailController.text.trim();
                if (email.isEmpty) return;
                Navigator.pop(dialogContext, (email: email, role: selectedRole));
              },
              child: Text(l10n.inviteAction),
            ),
          ],
        ),
      ),
    );
    _disposeLater([emailController]);
    if (result == null || !mounted) return;

    final repository = ref.read(teamRepositoryProvider);
    await _run(() async {
      final member = await repository.buildMemberFromEmail(
        teamId: widget.teamId,
        email: result.email,
        role: result.role,
      );
      if (member == null) {
        _showSnack(
          locale == 'de'
              ? 'Kein Nutzer mit dieser E-Mail gefunden.'
              : 'No user found with this email.',
        );
        return;
      }
      final existing = await repository.fetchMember(widget.teamId, member.userId);
      if (existing != null) {
        _showSnack(
          locale == 'de'
              ? 'Dieser Nutzer ist bereits Mitglied.'
              : 'This user is already a member.',
        );
        return;
      }
      await repository.addMember(teamId: widget.teamId, member: member);
    });
  }

  Future<void> _onUpdateMemberRole(
    TeamMember member,
    TeamMemberRole newRole,
  ) async {
    await _run(
      () => ref
          .read(teamRepositoryProvider)
          .updateMember(
            teamId: widget.teamId,
            member: member.copyWith(role: newRole),
          ),
    );
  }

  Future<void> _onRemoveMember(String memberId) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await _confirm(
      title: l10n.teamMemberRemoveTitle,
      content: l10n.teamMemberRemoveContent,
      confirmLabel: l10n.removeAction,
    );
    if (confirmed != true) return;

    await _run(
      () => ref
          .read(teamRepositoryProvider)
          .removeMember(teamId: widget.teamId, memberId: memberId),
    );
  }

  // --- Nachrichten -----------------------------------------------------------------

  Future<bool> _onSendMessage(String content) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final memberName = _currentUserMember?.displayName.trim() ?? '';
    final authorName = memberName.isNotEmpty
        ? memberName
        : _fallbackDisplayName(user);
    final memberAvatar = _currentUserMember?.avatarPhotoUrl ?? '';
    final now = DateTime.now().toUtc();

    return _run(
      () => ref
          .read(teamRepositoryProvider)
          .sendMessage(
            teamId: widget.teamId,
            message: TeamMessage(
              id: '',
              teamId: widget.teamId,
              authorId: user.uid,
              authorName: authorName,
              authorAvatarUrl: memberAvatar.isNotEmpty
                  ? memberAvatar
                  : (user.photoURL ?? ''),
              content: content,
              createdAt: now,
              updatedAt: now,
            ),
          ),
    );
  }

  Future<void> _onEditMessage(TeamMessage message) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: message.content);

    final content = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.teamMessageEditTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.teamMessageEditLabel),
          maxLines: 3,
          maxLength: 2000,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(dialogContext, text);
            },
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
    _disposeLater([controller]);
    if (content == null || content == message.content || !mounted) return;

    await _run(
      () => ref
          .read(teamRepositoryProvider)
          .updateMessage(
            teamId: widget.teamId,
            message: message.copyWith(content: content),
          ),
    );
  }

  Future<void> _onDeleteMessage(String messageId) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await _confirm(
      title: l10n.teamMessageDeleteTitle,
      content: l10n.teamMessageDeleteContent,
      confirmLabel: l10n.deleteAction,
    );
    if (confirmed != true) return;

    await _run(
      () => ref
          .read(teamRepositoryProvider)
          .deleteMessage(teamId: widget.teamId, messageId: messageId),
    );
  }

  // --- UI -----------------------------------------------------------------------

  /// Nicht-Mitglieder duerfen Mitglieder/Nachrichten laut Rules nicht lesen.
  /// Statt einer rohen permission-denied-Fehlermeldung zeigen wir einen Hinweis.
  Widget _noAccess(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(l10n.teamUpdatePermissionError, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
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

    final team = _loadedTeam;
    if (team == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editTeamTitle)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage ?? l10n.teamNotFoundError),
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
        title: Text(team.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
                Tab(icon: const Icon(Icons.info_outline)),
                Tab(icon: const Icon(Icons.calendar_month)),
                Tab(icon: const Icon(Icons.group)),
                Tab(icon: const Icon(Icons.chat_bubble_outline)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          TeamInfoTab(
            teamId: widget.teamId,
            initialTeam: team,
            onSave: _onTeamInfoSaved,
            canEdit: _isOwner,
          ),
          TeamTrainingTab(
            teamId: widget.teamId,
            canManageTrainings: _canManage,
            onAddTraining: _onAddTraining,
            onEditTraining: _onEditTraining,
            onDeleteTraining: _onDeleteTraining,
          ),
          _isActiveMember
              ? TeamMembersTab(
                  teamId: widget.teamId,
                  ownerId: team.createdBy,
                  currentUserId: _currentUserId,
                  currentUserRole: _effectiveRole,
                  canManageMembers: _canManage,
                  onAddMember: _onAddMember,
                  onUpdateRole: _onUpdateMemberRole,
                  onRemoveMember: _onRemoveMember,
                )
              : _noAccess(l10n),
          _isActiveMember
              ? TeamMessagesTab(
                  teamId: widget.teamId,
                  currentUserId: _currentUserId,
                  canPostMessages: true,
                  canModerate: _canManage,
                  onSendMessage: _onSendMessage,
                  onEditMessage: _onEditMessage,
                  onDeleteMessage: _onDeleteMessage,
                )
              : _noAccess(l10n),
        ],
      ),
    );
  }
}
