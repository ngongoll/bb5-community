import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/country_service.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../data/team_repository.dart';
import '../../domain/team.dart';

class TeamInfoTab extends ConsumerStatefulWidget {
  const TeamInfoTab({
    super.key,
    required this.teamId,
    required this.initialTeam,
    required this.onSave,
  });

  final String teamId;
  final Team initialTeam;
  final Future<void> Function(Team) onSave;

  @override
  ConsumerState<TeamInfoTab> createState() => _TeamInfoTabState();
}

class _TeamInfoTabState extends ConsumerState<TeamInfoTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();

  late String _organizationType;
  late String _visibility;
  late bool _recruitingEnabled;
  bool _isSubmitting = false;
  String? _errorMessage;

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
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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
        status: widget.initialTeam.status,
        createdBy: widget.initialTeam.createdBy,
        createdAt: widget.initialTeam.createdAt,
        updatedAt: DateTime.now().toUtc(),
      );

      team.validate();

      final savedTeam = await repository.updateTeam(
        ownerUid: user.uid,
        teamId: widget.teamId,
        team: team,
      );

      if (!mounted) return;

      await widget.onSave(savedTeam);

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
                  if (text.isEmpty) return l10n.teamNameValidationMessage;
                  if (text.length < 2) return l10n.teamNameLengthMessage;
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
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: l10n.teamDescriptionLabel,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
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

                  return Column(
                    children: [
                      TextFormField(
                        controller: _cityController,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 80,
                        decoration: InputDecoration(
                          labelText: l10n.teamCityLabel,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final text = (value ?? '').trim();
                          if (text.isEmpty) return l10n.teamNameValidationMessage;
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownSearch<String>(
                        items: countries.map((c) => c.alpha2).toList(),
                        selectedItem: _countryController.text.trim().isNotEmpty
                            ? _countryController.text.trim().toUpperCase()
                            : null,
                        itemAsString: (item) =>
                            CountryService().getLocalizedName(item, locale),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: l10n.teamCountryLabel ?? 'Country',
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
                          if (value == null || value.isEmpty) {
                            return l10n.teamNameValidationMessage;
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _organizationType,
                items: Team.supportedOrganizationTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(
                            type == 'team'
                                ? l10n.teamTypeTeam ?? 'Team'
                                : l10n.teamTypeClub ?? 'Club',
                          ),
                        ))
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
                value: _visibility,
                items: Team.supportedVisibilities
                    .map((vis) => DropdownMenuItem(
                          value: vis,
                          child: Text(
                            vis == 'public'
                                ? l10n.teamVisibilityPublic
                                : l10n.teamVisibilityPrivate,
                          ),
                        ))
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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.teamRecruitingFieldLabel),
                value: _recruitingEnabled,
                onChanged: (value) => setState(() => _recruitingEnabled = value),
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
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Text(_isSubmitting ? l10n.loading : l10n.saveTeamAction ?? 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}