import 'dart:io';
import 'dart:typed_data';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/country_service.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_providers.dart';
import '../domain/user_profile.dart';
import 'location_search_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _displayNameController = TextEditingController();
  final _countryCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _bioController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _preferredLanguage = 'en';
  String _experienceLevel = 'beginner';
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  String? _errorMessage;
  String? _avatarPhotoUrl;
  String? _selectedCity;
  String? _selectedCountryCode;
  String? _selectedPostalCode;
  double? _selectedLatitude;
  double? _selectedLongitude;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  @override
  void dispose() {
    _displayNameController.dispose();
    _countryCodeController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    debugPrint('=== _saveProfile called ===');
    debugPrint('  user: ${user?.uid}');
    debugPrint('  _avatarPhotoUrl: $_avatarPhotoUrl');

    if (user == null) {
      debugPrint('=== _saveProfile aborted: no user ===');
      setState(() => _errorMessage = l10n.notAuthenticatedError);
      return;
    }

    if (!_formKey.currentState!.validate()) {
      debugPrint('=== _saveProfile aborted: form invalid ===');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(userProfileRepositoryProvider);
      final existingProfile = await repository.fetchProfile(user.uid);
      debugPrint('=== Existing profile fetched: ${existingProfile != null ? 'yes' : 'no'} ===');
      
      final profile =
          (existingProfile ??
                  UserProfile.empty(uid: user.uid, email: user.email ?? ''))
              .copyWith(
                uid: user.uid,
                displayName: _displayNameController.text.trim(),
                email: user.email ?? '',
                countryCode:
                    _selectedCountryCode?.trim().toUpperCase().isEmpty ?? true
                        ? null
                        : _selectedCountryCode!.trim().toUpperCase(),
                city: _cityController.text.trim().isEmpty
                    ? null
                    : _cityController.text.trim(),
                preferredLanguage: _preferredLanguage,
                experienceLevel: _experienceLevel,
                bio: _bioController.text.trim().isEmpty
                    ? null
                    : _bioController.text.trim(),
                avatarPhotoUrl: _avatarPhotoUrl,
                updatedAt: DateTime.now().toUtc(),
              );

      debugPrint('=== Profile to save ===');
      debugPrint('  uid: ${profile.uid}');
      debugPrint('  displayName: ${profile.displayName}');
      debugPrint('  avatarPhotoUrl: ${profile.avatarPhotoUrl}');

      profile.validate();
      await repository.updateProfile(profile);
      debugPrint('=== Profile saved successfully ===');

      if (!mounted) return;
      context.pop();
    } on StateError catch (error) {
      debugPrint('=== Profile save StateError: ${error.message} ===');
      setState(() => _errorMessage = error.message);
    } on ArgumentError catch (error) {
      debugPrint('=== Profile save ArgumentError: ${error.message} ===');
      setState(() => _errorMessage = error.message);
    } catch (error, stackTrace) {
      debugPrint('=== Profile save error ===');
      debugPrint('  error: $error');
      debugPrint('  stackTrace: $stackTrace');
      setState(() => _errorMessage = '$error');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final picker = ImagePicker();

    debugPrint('=== _pickImage called with source: $source ===');

    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      debugPrint('=== ImagePicker result: ${pickedFile != null ? 'success' : 'cancelled'} ===');

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();

        debugPrint('=== Picked image details ===');
        debugPrint('  name: ${pickedFile.name}');
        debugPrint('  path: ${pickedFile.path}');
        debugPrint('  size: ${bytes.length} bytes (${(bytes.length / 1024).toStringAsFixed(1)} KB)');
        debugPrint('  mimeType: ${pickedFile.mimeType}');

        // Check file size (5MB limit)
        if (bytes.length > 5 * 1024 * 1024) {
          debugPrint('=== File too large: ${bytes.length} > 5MB ===');
          if (mounted) {
            setState(() => _errorMessage = l10n.avatarSizeError);
          }
          return;
        }

        // Check file format by extension (more permissive for iOS)
        final name = pickedFile.name.toLowerCase();
        final validExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.heic', '.heif'];
        final hasValidExtension = validExtensions.any((ext) => name.endsWith(ext));
        
        if (!hasValidExtension && !name.contains('.')) {
          // Some iOS files might not have extension in name, allow if it's a photo
          debugPrint('No extension found in filename, allowing upload');
        } else if (!hasValidExtension) {
          debugPrint('=== Invalid file format: $name ===');
          if (mounted) {
            setState(() => _errorMessage = l10n.avatarFormatError);
          }
          return;
        }

        if (mounted) {
          setState(() {
            _selectedImage = pickedFile;
            _selectedImageBytes = bytes;
            _errorMessage = null;
          });
          debugPrint('=== State updated, calling _uploadAvatar ===');
          // Automatically upload the avatar
          _uploadAvatar();
        }
      }
    } catch (e, stackTrace) {
      debugPrint('=== Pick image error: $e ===');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) {
        setState(() => _errorMessage = l10n.avatarError);
      }
    }
  }

Future<void> _uploadAvatar() async {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    debugPrint('=== _uploadAvatar called ===');
    debugPrint('  user: ${user?.uid}');
    debugPrint('  _selectedImage: ${_selectedImage != null ? "exists" : "null"}');

    if (user == null || _selectedImage == null) {
      debugPrint('=== _uploadAvatar aborted: user or image null ===');
      return;
    }

    setState(() {
      _isUploadingAvatar = true;
      _errorMessage = null;
    });

    try {
      // Determine file extension and content type from the picked file
      final fileName = _selectedImage!.name;
      final extension = fileName.contains('.')
          ? fileName.substring(fileName.lastIndexOf('.'))
          : '.jpg';

      // Debug: print file info
      debugPrint('=== Upload details ===');
      debugPrint('  fileName: $fileName');
      debugPrint('  extension: $extension');
      debugPrint('  path: ${_selectedImage!.path}');
      debugPrint('  storage path: avatars/${user.uid}$extension');

      String contentType;
      switch (extension.toLowerCase()) {
        case '.png':
          contentType = 'image/png';
          break;
        case '.webp':
          contentType = 'image/webp';
          break;
        case '.jpg':
        case '.jpeg':
        default:
          contentType = 'image/jpeg';
          break;
      }
      debugPrint('  contentType: $contentType');

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('avatars')
          .child('${user.uid}$extension');

      final metadata = SettableMetadata(
        contentType: contentType,
        customMetadata: {'uploadedBy': user.uid},
      );

      debugPrint('=== Starting upload... ===');
      final uploadTask = storageRef.putFile(
        File(_selectedImage!.path),
        metadata,
      );
      final snapshot = await uploadTask;

      debugPrint('=== Upload completed ===');
      debugPrint('  state: ${snapshot.state}');
      debugPrint('  bytesTransferred: ${snapshot.bytesTransferred}');
      debugPrint('  totalBytes: ${snapshot.totalBytes}');
      debugPrint('  ref: ${snapshot.ref.fullPath}');

      if (snapshot.state == TaskState.success) {
        debugPrint('=== Getting download URL... ===');
        final downloadUrl = await storageRef.getDownloadURL();
        debugPrint('  downloadUrl: $downloadUrl');
        
        if (mounted) {
          setState(() {
            _avatarPhotoUrl = downloadUrl;
            _selectedImage = null;
            _selectedImageBytes = null;
            _isUploadingAvatar = false;
          });
          debugPrint('=== Avatar URL set in state ===');
          debugPrint('  _avatarPhotoUrl: $_avatarPhotoUrl');
        }
      } else {
        debugPrint('=== Upload failed with state: ${snapshot.state} ===');
        throw StateError('Upload failed with state: ${snapshot.state}');
      }
    } catch (error, stackTrace) {
      debugPrint('=== Avatar upload error ===');
      debugPrint('  error: $error');
      debugPrint('  stackTrace: $stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = '$error';
          _isUploadingAvatar = false;
        });
      }
    }
  }

  Future<void> _removeAvatar() async {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    if (user == null || _avatarPhotoUrl == null) {
      return;
    }

    setState(() {
      _isUploadingAvatar = true;
      _errorMessage = null;
    });

    try {
      final storageRef = FirebaseStorage.instance.refFromURL(_avatarPhotoUrl!);
      await storageRef.delete();

      if (mounted) {
        setState(() {
          _avatarPhotoUrl = null;
          _isUploadingAvatar = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = l10n.avatarError;
          _isUploadingAvatar = false;
        });
      }
    }
  }

  void _showAvatarOptions() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: Text(l10n.avatarCameraAction),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(l10n.avatarGalleryAction),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_avatarPhotoUrl != null || _selectedImage != null)
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: Colors.red),
                title: Text(
                  l10n.avatarRemoveAction,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _removeAvatar();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.profileTitle)),
        body: Center(child: Text(l10n.notAuthenticatedError)),
      );
    }

    String _buildAvatarUrl(String url) {
      final ts = DateTime.now().millisecondsSinceEpoch;
      return url.contains('?') ? '$url&ts=$ts' : '$url?ts=$ts';
    }

    final profileAsync = ref.watch(userProfileStreamProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle)),
      body: profileAsync.when(
        data: (profile) {
          if (profile != null) {
            debugPrint('=== build: profile loaded from stream ===');
            debugPrint('  profile.avatarPhotoUrl: ${profile.avatarPhotoUrl}');
            debugPrint('  _avatarPhotoUrl (state): $_avatarPhotoUrl');
            debugPrint('  _selectedImageBytes: ${_selectedImageBytes != null ? "exists" : "null"}');
            
            _displayNameController.text = _displayNameController.text.isEmpty
                ? profile.displayName
                : _displayNameController.text;
            _countryCodeController.text = _countryCodeController.text.isEmpty
                ? (profile.countryCode != null 
                    ? CountryService().getLocalizedName(
                        profile.countryCode!,
                        Localizations.localeOf(context).languageCode,
                      )
                    : '')
                : _countryCodeController.text;
            _selectedCountryCode ??= profile.countryCode;
            _cityController.text = _cityController.text.isEmpty
                ? (profile.city ?? '')
                : _cityController.text;
            _selectedCity ??= profile.city;
            _bioController.text = _bioController.text.isEmpty
                ? (profile.bio ?? '')
                : _bioController.text;
            _preferredLanguage = profile.preferredLanguage;
            _experienceLevel = profile.experienceLevel;
            _avatarPhotoUrl ??= profile.avatarPhotoUrl;
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar section
                    Center(
                      child: Stack(
                        children: [
                          _selectedImageBytes != null
                              ? CircleAvatar(
                                  radius: 60,
                                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                  backgroundImage: MemoryImage(_selectedImageBytes!),
                                )
                              : _avatarPhotoUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        _buildAvatarUrl(_avatarPhotoUrl!),
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          debugPrint('=== Edit profile avatar load ERROR ===');
                                          debugPrint('  url: ${_buildAvatarUrl(_avatarPhotoUrl!)}');
                                          debugPrint('  error: $error');
                                          return Container(
                                            width: 120,
                                            height: 120,
                                            color: theme.colorScheme.surfaceContainerHighest,
                                            child: Icon(
                                              Icons.person_rounded,
                                              size: 60,
                                              color: theme.colorScheme.onSurfaceVariant,
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : CircleAvatar(
                                      radius: 60,
                                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: 60,
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.colorScheme.surface,
                                  width: 3,
                                ),
                              ),
                              child: IconButton(
                                icon: _isUploadingAvatar
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                onPressed: _isUploadingAvatar ? null : _showAvatarOptions,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _displayNameController,
                      decoration: InputDecoration(
                        labelText: l10n.displayNameLabel,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().length < 2) {
                          return l10n.displayNameValidationMessage;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    LocationSearchField(
                      initialCity: _selectedCity,
                      initialCountryCode: _selectedCountryCode,
                      initialPostalCode: _selectedPostalCode,
                      onLocationSelected: ({
                        required String city,
                        required String countryCode,
                        String? postalCode,
                        required double latitude,
                        required double longitude,
                      }) {
                        setState(() {
                          _selectedCity = city;
                          _selectedCountryCode = countryCode;
                          _selectedPostalCode = postalCode;
                          _selectedLatitude = latitude;
                          _selectedLongitude = longitude;
                        });
                        if (countryCode.isNotEmpty) {
                          _countryCodeController.text =
                              CountryService().getLocalizedName(
                            countryCode,
                            Localizations.localeOf(context).languageCode,
                          );
                        }
                      },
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
                          debugPrint('Country loading error: ${snapshot.error}');
                          return Text('Error loading countries: ${snapshot.error}');
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('No countries found');
                        }
                        final countries = snapshot.data!;
                        // Sort by localized name
                        final locale = Localizations.localeOf(context).languageCode;
                        countries.sort((a, b) => a.getLocalizedName(locale)
                            .compareTo(b.getLocalizedName(locale)));

                        return DropdownSearch<String>(
                          items: countries.map((c) => c.alpha2).toList(),
                          selectedItem: _selectedCountryCode?.isNotEmpty == true
                              ? _selectedCountryCode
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
                                hintText: 'Suche Land...',
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            itemBuilder: (context, item, isSelected) {
                              final country = countries
                                  .firstWhere((c) => c.alpha2 == item);
                              return ListTile(
                                title:
                                    Text(country.getLocalizedName(locale)),
                                selected: isSelected,
                              );
                            },
                          ),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedCountryCode = value;
                                _countryCodeController.text =
                                    CountryService().getLocalizedName(
                                  value,
                                  locale,
                                );
                              });
                            }
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        labelText: l10n.cityLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue:
                          UserProfile.supportedLanguages.contains(_preferredLanguage)
                              ? _preferredLanguage
                              : 'en',
                      items: UserProfile.supportedLanguages
                          .map(
                            (language) => DropdownMenuItem(
                              value: language,
                              child: Text(language.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _preferredLanguage = value);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: l10n.languageLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue:
                          UserProfile.supportedExperienceLevels.contains(_experienceLevel)
                              ? _experienceLevel
                              : 'beginner',
                      items: UserProfile.supportedExperienceLevels
                          .map(
                            (level) => DropdownMenuItem(
                              value: level,
                              child: Text(level),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _experienceLevel = value);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: l10n.experienceLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.bioLabel,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().length > 300) {
                          return l10n.bioValidationMessage;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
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
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        _isSaving ? l10n.loading : l10n.saveProfileAction,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        error: (error, stackTrace) {
          return Center(child: Text('${l10n.profileLoadError}: $error'));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}