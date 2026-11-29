import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../data/team_repository.dart';
import '../../domain/team_message.dart';

class TeamMessagesTab extends ConsumerStatefulWidget {
  const TeamMessagesTab({
    super.key,
    required this.teamId,
    required this.currentUserId,
    required this.canPostMessages,
    required this.onSendMessage,
    required this.onEditMessage,
    required this.onDeleteMessage,
    this.canModerate = false,
  });

  final String teamId;
  final String? currentUserId;
  final bool canPostMessages;

  /// admin/coach duerfen fremde Nachrichten loeschen (Rules erlauben das).
  final bool canModerate;

  /// Gibt true zurueck, wenn die Nachricht gesendet wurde.
  final Future<bool> Function(String) onSendMessage;
  final void Function(TeamMessage) onEditMessage;
  final void Function(String) onDeleteMessage;

  @override
  ConsumerState<TeamMessagesTab> createState() => _TeamMessagesTabState();
}

class _TeamMessagesTabState extends ConsumerState<TeamMessagesTab> {
  final _messageController = TextEditingController();
  late final Stream<List<TeamMessage>> _stream;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _stream = ref
        .read(teamRepositoryProvider)
        .watchMessages(widget.teamId, limit: 100);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    // Text erst nach erfolgreichem Senden loeschen, sonst geht er bei einem
    // Fehler (z.B. permission-denied) verloren.
    final ok = await widget.onSendMessage(text);
    if (!mounted) return;
    if (ok) _messageController.clear();
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<TeamMessage>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              // Aelteste zuerst im Stream; mit reverse:true steht die neueste
              // Nachricht unten und die Liste startet dort.
              final messages = snapshot.data!.reversed.toList();

              return ListView.separated(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final isOwn = message.authorId == widget.currentUserId;
                  return _MessageCard(
                    message: message,
                    canEdit: isOwn,
                    canDelete: isOwn || widget.canModerate,
                    onEdit: () => widget.onEditMessage(message),
                    onDelete: () => widget.onDeleteMessage(message.id),
                  );
                },
              );
            },
          ),
        ),
        if (widget.canPostMessages)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      labelText: l10n.teamMessagePlaceholder,
                      border: const OutlineInputBorder(),
                    ),
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: FilledButton.icon(
                    onPressed: _isSending ? null : _submitMessage,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(l10n.teamMessageSendAction),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.message,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final TeamMessage message;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: message.authorAvatarUrl.isNotEmpty
                      ? NetworkImage(message.authorAvatarUrl)
                      : null,
                  child: message.authorAvatarUrl.isEmpty
                      ? Text(
                          message.authorName.isNotEmpty
                              ? message.authorName[0].toUpperCase()
                              : '?',
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message.authorName, style: theme.textTheme.titleSmall),
                      Text(
                        '${message.createdAt.toLocal().toString().substring(0, 16)}'
                        '${message.isEdited ? ' \u2022 ${l10n.teamMessageEditedLabel}' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canEdit || canDelete)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      if (canEdit)
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.teamMessageEditTitle),
                        ),
                      if (canDelete)
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.teamMessageDeleteTitle),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(message.content),
          ],
        ),
      ),
    );
  }
}
