import 'dart:typed_data';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/country_service.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../data/team_logo_processor.dart';
import '../../data/team_repository.dart';
import '../../domain/team.dart';

class TeamInfoTab extends ConsumerStatefulWidget {
  const TeamInfoTab({
    super.key,
    required this.teamId,
    required this.initialTeam,
    required this.onSave,
    this.canEdit = true,
  });

  final String teamId;
  final Team initialTeam;
  final Future<void> Function(Team) onSave;

  /// Nur der Ersteller darf das Team-Dokument aendern (Firestore-Rules).
  final bool canEdit;

  @override
  ConsumerState<TeamInfoTab> createState() => _TeamInfoTabState();
}

class _TeamInfoTabState extends ConsumerState<TeamInfoTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();

  // Einmal laden statt bei jedem build() neu.
  late final Future<List<Country>> _countriesFuture;

  late String _organizationType;
  late String _visibility;
  late bool _recruitingEnabled;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Logo: aktuell gespeicherte URL, ggf. neu gewaehltes (bereits verkleinertes)
  // Bild und Markierung zum Entfernen. Hochgeladen wird erst beim Speichern.
  late String _logoUrl;
  ProcessedLogo? _newLogo;
  bool _removeLogo = false;
  bool _isProcessingLogo = false;

  @override
  void initState() {
    super.initState();
    final team = widget.initialTeam;
    _nameController.text = team.name;
    _descriptionController.text = team.description;
    _cityController.text = team.city;
    _countryController.text = team.countryCode;
    _organizationType = team.organizationType;
    _visibility = team.visibility;
    _recruitingEnabled = team.recruitingEnabled;
    _logoUrl = team.logoUrl;
    _countriesFuture = CountryService().loadCountries();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  bool get _isDe => Localizations.localeOf(context).languageCode == 'de';

  Future<void> _pickLogo() async {
    setState(() => _errorMessage = null);
    try {
      // maxWidth/maxHeight reduziert schon beim Einlesen den Speicherbedarf
      // grosser Kamerafotos; die eigentliche Verkleinerung macht der Processor.
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (file == null) return;

      setState(() => _isProcessingLogo = true);
      final raw = await file.readAsBytes();
      final processed = await TeamLogoProcessor.process(raw);
      if (!mounted) return;
      setState(() {
        _newLogo = processed;
        _removeLogo = false;
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message == 'image-too-large'
            ? (_isDe
                  ? 'Das Bild konnte nicht auf 50 KB verkleinert werden.'
                  : 'The image could not be reduced to 50 KB.')
            : (_isDe
                  ? 'Dieses Bildformat wird nicht unterstuetzt.'
                  : 'This image format is not supported.');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _isDe
            ? 'Das Bild konnte nicht geladen werden.'
            : 'The image could not be loaded.';
      });
    } finally {
      if (mounted) setState(() => _isProcessingLogo = false);
    }
  }

  void _clearLogo() {
    setState(() {
      _newLogo = null;
      _removeLogo = _logoUrl.isNotEmpty;
    });
  }

  Widget _buildLogoSection(ThemeData theme) {
    final hasLogo = _newLogo != null || (_logoUrl.isNotEmpty && !_removeLogo);

    Widget preview;
    if (_isProcessingLogo) {
      preview = const Center(child: CircularProgressIndicator(strokeWidth: 2));
    } else if (_newLogo != null) {
      preview = Image.memory(_newLogo!.bytes, fit: BoxFit.cover);
    } else if (_logoUrl.isNotEmpty && !_removeLogo) {
      preview = Image.network(
        _logoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
      );
    } else {
      preview = Icon(
        Icons.groups_rounded,
        size: 40,
        color: theme.colorScheme.onSurfaceVariant,
      );
    }

    return Row(
      children: [
        Container(
          width: 96,
          height: 96,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: preview,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isProcessingLogo || _isSubmitting
                        ? null
                        : _pickLogo,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(_isDe ? 'Logo waehlen' : 'Choose logo'),
                  ),
                  if (hasLogo)
                    TextButton(
                      onPressed: _isSubmitting ? null : _clearLogo,
                      child: Text(_isDe ? 'Entfernen' : 'Remove'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _newLogo != null
                    ? '${_newLogo!.width}\u00d7${_newLogo!.height} px, '
                          '${(_newLogo!.bytes.length / 1024).toStringAsFixed(1)} KB'
                    : (_isDe
                          ? 'Wird automatisch auf max. 200 px und 50 KB verkleinert.'
                          : 'Automatically resized to max. 200 px and 50 KB.'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (Firebase.apps.isEmpty) {
      setState(() => _errorMessage = l10n.teamUpdateError);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      context.go('/login?redirect=/teams/${widget.teamId}');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(teamRepositoryProvider);

      // 1) Neues Logo hochladen (Pfad enthaelt die UID, siehe storage.rules)
      var logoUrl = _removeLogo ? '' : _logoUrl;
      String? uploadedUrl;
      if (_newLogo != null) {
        uploadedUrl = await repository.uploadTeamLogo(
          ownerUid: user.uid,
          teamId: widget.teamId,
          bytes: _newLogo!.bytes,
          contentType: _newLogo!.contentType,
          extension: _newLogo!.extension,
        );
        logoUrl = uploadedUrl;
      }

      final team = widget.initialTeam.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        city: _cityController.text.trim(),
        countryCode: _countryController.text.trim().toUpperCase(),
        organizationType: _organizationType,
        visibility: _visibility,
        recruitingEnabled: _recruitingEnabled,
        logoUrl: logoUrl,
        updatedAt: DateTime.now().toUtc(),
      );

      team.validate();

      // 2) Team speichern; bei Fehler das gerade hochgeladene Logo wieder weg.
      final Team savedTeam;
      try {
        savedTeam = await repository.updateTeam(
          ownerUid: user.uid,
          teamId: widget.teamId,
          team: team,
        );
      } catch (_) {
        if (uploadedUrl != null) await repository.deleteLogoByUrl(uploadedUrl);
        rethrow;
      }

      // 3) Altes Logo aufraeumen
      final previousUrl = _logoUrl;
      if (previousUrl.isNotEmpty && previousUrl != savedTeam.logoUrl) {
        await repository.deleteLogoByUrl(previousUrl);
      }
      if (mounted) {
        setState(() {
          _logoUrl = savedTeam.logoUrl;
          _newLogo = null;
          _removeLogo = false;
        });
      }

      if (!mounted) return;
      await widget.onSave(savedTeam);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teamUpdateSuccessMessage(savedTeam.name))),
      );
    } on FirebaseException catch (error, stack) {
      debugPrint('Team update failed (Firebase): plugin=${error.plugin} '
          'code=${error.code} message=${error.message}\n$stack');
      if (!mounted) return;
      setState(() => _errorMessage = _messageForFirestoreError(error, l10n));
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = '${error.message}');
    } catch (error, stack) {
      debugPrint('Team update failed (unexpected): $error\n$stack');
      if (!mounted) return;
      setState(() => _errorMessage = l10n.teamUpdateError);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _messageForFirestoreError(
    FirebaseException error,
    AppLocalizations l10n,
  ) {
    // 'unauthorized' ist der Permission-Fehler von Firebase Storage.
    if (error.code == 'permission-denied' || error.code == 'unauthorized') {
      return l10n.teamUpdatePermissionError;
    }
    if (error.code == 'unavailable') return l10n.teamUpdateNetworkError;
    // Code mit anzeigen, damit der Fehler ohne Konsole diagnostizierbar ist.
    return '${l10n.teamUpdateError} (${error.plugin}/${error.code})';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          // Nicht-Owner sehen die Daten, koennen aber nichts aendern.
          child: AbsorbPointer(
            absorbing: !widget.canEdit,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.teamInfoTitle, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 20),
                  _buildLogoSection(theme),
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
                      if (text.length < 2) return l10n.teamNameValidationMessage;
                      if (text.length > Team.maxNameLength) {
                        return l10n.teamNameLengthMessage;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    maxLength: Team.maxDescriptionLength,
                    decoration: InputDecoration(
                      labelText: l10n.teamDescriptionLabel,
                      border: const OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Stadt ausserhalb des FutureBuilders, damit sie auch bei
                  // Ladefehlern der Laenderliste editierbar bleibt. Optional,
                  // wie in Team.validate() und den Rules.
                  TextFormField(
                    controller: _cityController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: Team.maxCityLength,
                    decoration: InputDecoration(
                      labelText: l10n.cityLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<Country>>(
                    future: _countriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          height: 56,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (snapshot.hasError ||
                          !snapshot.hasData ||
                          snapshot.data!.isEmpty) {
                        return Text('${snapshot.error ?? 'No countries found'}');
                      }
                      final locale = Localizations.localeOf(context).languageCode;
                      // Kopie, damit eine gecachte Liste nicht mutiert wird.
                      final countries = [...snapshot.data!]
                        ..sort(
                          (a, b) => a
                              .getLocalizedName(locale)
                              .compareTo(b.getLocalizedName(locale)),
                        );

                      return DropdownSearch<String>(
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
                            decoration: const InputDecoration(
                              hintText: 'Search country...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) {
                            final country =
                                countries.firstWhere((c) => c.alpha2 == item);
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
                          if (value == null || value.length != 2) {
                            return l10n.countryCodeValidationMessage;
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    initialValue: _organizationType,
                    items: Team.supportedOrganizationTypes
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(
                              type == 'team' ? l10n.teamTypeTeam : l10n.teamTypeClub,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _organizationType = value);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.teamOrganizationTypeLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _visibility,
                    items: Team.supportedVisibilities
                        .map(
                          (vis) => DropdownMenuItem(
                            value: vis,
                            child: Text(
                              vis == 'public'
                                  ? l10n.teamVisibilityPublic
                                  : l10n.teamVisibilityPrivate,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _visibility = value);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.teamVisibilityLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.teamRecruitingFieldLabel),
                    value: _recruitingEnabled,
                    onChanged: (value) =>
                        setState(() => _recruitingEnabled = value),
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  if (widget.canEdit)
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: Text(
                        _isSubmitting ? l10n.loading : l10n.saveTeamAction,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
