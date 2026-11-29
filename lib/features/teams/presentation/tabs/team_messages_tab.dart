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
  });

  final String teamId;
  final String? currentUserId;
  final bool canPostMessages;
  final void Function(String) onSendMessage;
  final void Function(TeamMessage) onEditMessage;
  final void Function(String) onDeleteMessage;

  @override
  ConsumerState<TeamMessagesTab> createState() => _TeamMessagesTabState();
}

class _TeamMessagesTabState extends ConsumerState<TeamMessagesTab> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submitMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      widget.onSendMessage(text);
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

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
                    isOwn: message.authorId == widget.currentUserId,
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
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      labelText: l10n.teamMessagePlaceholder,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _submitMessage(),
                    maxLines: null,
                    maxLength: 2000,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _submitMessage,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(l10n.teamMessageSendAction ?? 'Send'),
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
                      ? Text(message.authorName.isNotEmpty
                          ? message.authorName[0].toUpperCase()
                          : '?')
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.authorName,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        '${message.createdAt.toLocal().toString().substring(0, 16)}'
                        '${message.isEdited ? ' \u2022 ${l10n.teamMessageEditedLabel}' : ''}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (isOwn)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.teamMessageEditTitle),
                      ),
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