import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/interest_category_service.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_providers.dart';

/// Muss zu UserProfile.validate() und den Firestore-Rules passen.
const int kMaxInterests = 10;

/// Zeigt die Interessen des Nutzers auf der Profilseite an und bietet einen
/// eigenen Editor (Bottom Sheet) an. Der Editor speichert ausschliesslich die
/// Interessen und ist vom Profil-Formular komplett getrennt.
class ProfileInterestsCard extends ConsumerStatefulWidget {
  const ProfileInterestsCard({super.key, required this.selectedIds});

  final List<String> selectedIds;

  @override
  ConsumerState<ProfileInterestsCard> createState() =>
      _ProfileInterestsCardState();
}

class _ProfileInterestsCardState extends ConsumerState<ProfileInterestsCard> {
  late final Future<List<InterestCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = InterestCategoryService().loadCategories();
  }

  bool get _isDe => Localizations.localeOf(context).languageCode == 'de';

  Future<void> _openEditor(List<InterestCategory> categories) async {
    final l10n = AppLocalizations.of(context)!;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _InterestsEditorSheet(
        categories: categories,
        initialIds: widget.selectedIds.toSet(),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileInterestsSuccess)),
      );
    }
  }

  Widget _buildChips(
    List<InterestCategory> categories,
    String locale,
    ThemeData theme,
  ) {
    final selected = widget.selectedIds.toSet();
    final groups = <Widget>[];

    for (final category in categories) {
      final selectedSubs = [
        for (final sub in category.subcategories)
          if (selected.contains(sub.id)) sub,
      ];
      if (!selected.contains(category.id) && selectedSubs.isEmpty) continue;

      groups.add(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Chip(
              label: Text(category.getLocalizedName(locale)),
              backgroundColor: theme.colorScheme.primaryContainer,
              labelStyle: TextStyle(color: theme.colorScheme.onPrimaryContainer),
              side: BorderSide.none,
            ),
            for (final sub in selectedSubs)
              Chip(
                label: Text(sub.getLocalizedName(locale)),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      );
    }

    if (groups.isEmpty) {
      return Text(
        _isDe
            ? 'Noch keine Interessen ausgewählt.'
            : 'No interests selected yet.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          groups[i],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<List<InterestCategory>>(
          future: _categoriesFuture,
          builder: (context, snapshot) {
            final categories = snapshot.data;
            final canEdit = categories != null && categories.isNotEmpty;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.category_rounded,
                      size: 24,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.profileInterestsLabel,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: canEdit ? () => _openEditor(categories) : null,
                      icon: const Icon(Icons.edit_rounded),
                      tooltip: l10n.profileInterestsLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())
                else if (snapshot.hasError || !canEdit)
                  Text(
                    l10n.profileInterestsError,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  )
                else
                  _buildChips(categories, locale, theme),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InterestsEditorSheet extends ConsumerStatefulWidget {
  const _InterestsEditorSheet({
    required this.categories,
    required this.initialIds,
  });

  final List<InterestCategory> categories;
  final Set<String> initialIds;

  @override
  ConsumerState<_InterestsEditorSheet> createState() =>
      _InterestsEditorSheetState();
}

class _InterestsEditorSheetState extends ConsumerState<_InterestsEditorSheet> {
  late Set<String> _selected;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selected = {...widget.initialIds};
  }

  bool get _isDe => Localizations.localeOf(context).languageCode == 'de';

  void _apply(Set<String> next) {
    if (next.length > kMaxInterests) {
      setState(() {
        _error = _isDe
            ? 'Maximal $kMaxInterests Auswahlen möglich (Kategorien und Unterkategorien zählen einzeln).'
            : 'You can select at most $kMaxInterests items (categories and subcategories count individually).';
      });
      return;
    }
    setState(() {
      _selected = next;
      _error = null;
    });
  }

  void _toggleCategory(InterestCategory category, bool checked) {
    final ids = <String>{
      category.id,
      for (final sub in category.subcategories) sub.id,
    };
    final next = {..._selected};
    checked ? next.addAll(ids) : next.removeAll(ids);
    _apply(next);
  }

  void _toggleId(String id, bool checked) {
    final next = {..._selected};
    checked ? next.add(id) : next.remove(id);
    _apply(next);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _error = l10n.notAuthenticatedError);
      return;
    }

    // Veraltete IDs (Kategorie existiert nicht mehr) werden verworfen.
    final validIds = InterestCategoryService().allIds();
    final ids = _selected.where(validIds.contains).toList()..sort();

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await ref.read(userProfileRepositoryProvider).updateInterests(user.uid, ids);
      if (!mounted) return;
      // Das Profil kommt per Stream, die Karte aktualisiert sich von selbst.
      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Saving interests failed: $error');
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = l10n.profileInterestsError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileInterestsLabel,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        l10n.profileInterestsHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_selected.length}/$kMaxInterests',
                  style: theme.textTheme.labelLarge,
                ),
                IconButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final category in widget.categories) ...[
                  CheckboxListTile(
                    title: Text(
                      category.getLocalizedName(locale),
                      style: theme.textTheme.titleMedium,
                    ),
                    value: _selected.contains(category.id),
                    onChanged: _isSaving
                        ? null
                        : (checked) => _toggleCategory(category, checked == true),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                  for (final sub in category.subcategories)
                    CheckboxListTile(
                      title: Text(
                        sub.getLocalizedName(locale),
                        style: theme.textTheme.bodyMedium,
                      ),
                      value: _selected.contains(sub.id),
                      onChanged: _isSaving
                          ? null
                          : (checked) => _toggleId(sub.id, checked == true),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.only(left: 40),
                      dense: true,
                    ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving
                        ? l10n.profileInterestsSaving
                        : l10n.profileInterestsSave,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
