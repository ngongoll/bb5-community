import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../data/team_repository.dart';
import '../../domain/training_time.dart';

class TeamTrainingTab extends ConsumerStatefulWidget {
  const TeamTrainingTab({
    super.key,
    required this.teamId,
    required this.canManageTrainings,
    required this.onAddTraining,
    required this.onEditTraining,
    required this.onDeleteTraining,
  });

  final String teamId;
  final bool canManageTrainings;
  final VoidCallback onAddTraining;
  final void Function(TrainingTime) onEditTraining;
  final void Function(String) onDeleteTraining;

  @override
  ConsumerState<TeamTrainingTab> createState() => _TeamTrainingTabState();
}

class _TeamTrainingTabState extends ConsumerState<TeamTrainingTab> {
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
              Text(l10n.teamTrainingTitle, style: theme.textTheme.titleLarge),
              const Spacer(),
              if (widget.canManageTrainings)
                FilledButton.icon(
                  onPressed: widget.onAddTraining,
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
                      if (widget.canManageTrainings) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: widget.onAddTraining,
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
                    canEdit: widget.canManageTrainings,
                    onEdit: () => widget.onEditTraining(training),
                    onDelete: () => widget.onDeleteTraining(training.id),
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
          '${training.startTimeString} - ${training.endTimeString} \u2022 ${training.location}',
        ),
        trailing: canEdit
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: onEdit,
                    tooltip: l10n.teamTrainingEditTitle,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_rounded),
                    onPressed: onDelete,
                    tooltip: l10n.teamTrainingDeleteTitle,
                  ),
                ],
              )
            : null,
      ),
    );
  }
}