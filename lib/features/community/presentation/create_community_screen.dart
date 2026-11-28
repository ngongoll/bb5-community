import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../l10n/app_localizations.dart';
import '../data/community_providers.dart';
import '../domain/community.dart';
import 'community_dropdown_fields.dart';

class CreateCommunityScreen extends ConsumerStatefulWidget {
  const CreateCommunityScreen({super.key, this.communityId});

  final String? communityId;

  bool get isEditing => communityId != null && communityId!.trim().isNotEmpty;

  @override
  ConsumerState<CreateCommunityScreen> createState() => _CreateCommunityScreenState();
}

class _CreateCommunityScreenState extends ConsumerState<CreateCommunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  CommunityType _selectedType = CommunityType.sport;
  String? _selectedSport;
  String? _selectedCountryCode;
  String? _selectedRegionCode;
  final _cityController = TextEditingController();
  bool _isPublic = true;
  bool _isLoading = false;
  bool _isLoadingCommunity = false;
  Community? _loadedCommunity;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _isLoadingCommunity = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExistingCommunity());
    }
  }

  Future<void> _loadExistingCommunity() async {
    try {
      final repository = ref.read(communityRepositoryProvider);
      final community = await repository.fetchCommunity(widget.communityId!);
      if (community != null && mounted) {
        setState(() {
          _loadedCommunity = community;
          _nameController.text = community.name;
          _descriptionController.text = community.description ?? '';
          _selectedType = community.type;
          _selectedSport = community.sport;
          _selectedCountryCode = community.countryCode;
          _selectedRegionCode = community.regionCode;
          _cityController.text = community.city ?? '';
          _isPublic = community.isPublic;
          _isLoadingCommunity = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCommunity = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.isEditing ? l10n.editAction : l10n.createCommunityAction)),
        body: Center(child: Text(l10n.notAuthenticatedError)),
      );
    }

    if (_isLoadingCommunity) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editAction)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? l10n.editAction : l10n.createCommunityAction)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.communityNameLabel,
                hintText: l10n.communityNameLabel,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.requiredField;
                }
                if (value.trim().length < 3) {
                  return l10n.nameTooShort;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: l10n.communityDescriptionLabel,
                hintText: l10n.communityDescriptionLabel,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Text(l10n.communityTypeLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<CommunityType>(
              segments: [
                ButtonSegment<CommunityType>(
                  value: CommunityType.sport,
                  label: Text(l10n.communityTypeSport),
                  icon: const Icon(Icons.sports_baseball_rounded),
                ),
                ButtonSegment<CommunityType>(
                  value: CommunityType.region,
                  label: Text(l10n.communityTypeRegion),
                  icon: const Icon(Icons.location_on_rounded),
                ),
                ButtonSegment<CommunityType>(
                  value: CommunityType.custom,
                  label: Text(l10n.communityTypeCustom),
                  icon: const Icon(Icons.group_rounded),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedType = selection.first;
                  _selectedSport = null;
                  _selectedCountryCode = null;
                  _selectedRegionCode = null;
                  _cityController.clear();
                });
              },
            ),
            const SizedBox(height: 16),
            if (_selectedType == CommunityType.sport) ...[
              DropdownButtonFormField<String>(
                value: _selectedSport,
                decoration: InputDecoration(labelText: l10n.communitySportLabel),
                items: const [
                  DropdownMenuItem(value: 'baseball', child: Text('Baseball')),
                  DropdownMenuItem(value: 'softball', child: Text('Softball')),
                  DropdownMenuItem(value: 'baseball5', child: Text('Baseball5')),
                ],
                onChanged: (value) => setState(() => _selectedSport = value),
                validator: (value) {
                  if (_selectedType == CommunityType.sport && (value == null || value.isEmpty)) {
                    return l10n.requiredField;
                  }
                  return null;
                },
              ),
            ],
            if (_selectedType == CommunityType.region) ...[
              CountryDropdownField(
                label: l10n.communityCountryLabel,
                initialValue: _selectedCountryCode,
                onChanged: (value) {
                  setState(() {
                    _selectedCountryCode = value;
                    _selectedRegionCode = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedCountryCode != null)
                RegionDropdownField(
                  countryCode: _selectedCountryCode!,
                  label: l10n.communityRegionLabel,
                  initialValue: _selectedRegionCode,
                  onChanged: (value) => setState(() => _selectedRegionCode = value),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(labelText: l10n.communityCityLabel),
              ),
            ],
            const SizedBox(height: 24),
            SwitchListTile(
              title: Text(l10n.communityIsPublicLabel),
              value: _isPublic,
              onChanged: (value) => setState(() => _isPublic = value),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _isLoading ? null : _saveCommunity,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.isEditing ? l10n.editAction : l10n.communityCreateAction),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCommunity() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    print('=== CreateCommunityScreen._saveCommunity DEBUG ===');
    print('  currentUser: ${currentUser?.uid}');
    print('  isEditing: ${widget.isEditing}');
    print('  name: ${_nameController.text.trim()}');
    print('  type: $_selectedType');
    print('  sport: $_selectedSport');
    print('  countryCode: $_selectedCountryCode');
    print('  regionCode: $_selectedRegionCode');
    print('  city: ${_cityController.text.trim()}');
    print('  isPublic: $_isPublic');

    setState(() => _isLoading = true);

    try {
      if (widget.isEditing && _loadedCommunity != null) {
        // Update existing community
        final updatedCommunity = _loadedCommunity!.copyWith(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          type: _selectedType,
          sport: _selectedSport,
          countryCode: _selectedCountryCode,
          regionCode: _selectedRegionCode,
          city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
          isPublic: _isPublic,
          updatedAt: DateTime.now().toUtc(),
        );

        await ref.read(communityRepositoryProvider).updateCommunity(updatedCommunity);
      } else {
        // Create new community
        final community = Community(
          id: '',
          name: _nameController.text.trim(),
          type: _selectedType,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          sport: _selectedSport,
          countryCode: _selectedCountryCode,
          regionCode: _selectedRegionCode,
          city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
          isPublic: _isPublic,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
          createdBy: FirebaseAuth.instance.currentUser!.uid,
        );

        await ref.read(communityRepositoryProvider).createCommunity(community);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isEditing ? l10n.communityUpdated : l10n.communityCreated)),
        );
        context.pop();
      }
    } catch (e, stackTrace) {
      print('  ERROR in _saveCommunity: $e');
      print('  Stack: $stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.communityCreateError}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}