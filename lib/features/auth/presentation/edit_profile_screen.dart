import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/app_localizations.dart';
import '../data/auth_providers.dart';
import '../domain/user_profile.dart';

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

    if (user == null) {
      setState(() => _errorMessage = l10n.notAuthenticatedError);
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(userProfileRepositoryProvider);
      final existingProfile = await repository.fetchProfile(user.uid);
      final profile =
          (existingProfile ??
                  UserProfile.empty(uid: user.uid, email: user.email ?? ''))
              .copyWith(
                uid: user.uid,
                displayName: _displayNameController.text.trim(),
                email: user.email ?? '',
                countryCode:
                    _countryCodeController.text.trim().toUpperCase().isEmpty
                        ? null
                        : _countryCodeController.text.trim().toUpperCase(),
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

      profile.validate();
      await repository.updateProfile(profile);

      if (!mounted) return;
      context.pop();
    } on StateError catch (error) {
      setState(() => _errorMessage = error.message);
    } on ArgumentError catch (error) {
      setState(() => _errorMessage = error.message);
    } catch (_) {
      setState(() => _errorMessage = l10n.profileSaveError);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final picker = ImagePicker();

    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();

        // Check file size (5MB limit)
        if (bytes.length > 5 * 1024 * 1024) {
          if (mounted) {
            setState(() => _errorMessage = l10n.avatarSizeError);
          }
          return;
        }

        // Check file format
        final name = pickedFile.name.toLowerCase();
        if (!(name.endsWith('.jpg') ||
            name.endsWith('.jpeg') ||
            name.endsWith('.png') ||
            name.endsWith('.webp'))) {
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
          // Automatically upload the avatar
          _uploadAvatar();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = l10n.avatarError);
      }
    }
  }

  Future<void> _uploadAvatar() async {
    final user = FirebaseAuth.instance.currentUser;
    final l10n = AppLocalizations.of(context)!;

    if (user == null || _selectedImage == null) {
      return;
    }

    setState(() {
      _isUploadingAvatar = true;
      _errorMessage = null;
    });

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('avatars')
          .child('${user.uid}.jpg');

      final uploadTask = storageRef.putFile(File(_selectedImage!.path));
      final snapshot = await uploadTask;

      if (snapshot.state == TaskState.success) {
        final downloadUrl = await storageRef.getDownloadURL();
        if (mounted) {
          setState(() {
            _avatarPhotoUrl = downloadUrl;
            _selectedImage = null;
            _selectedImageBytes = null;
            _isUploadingAvatar = false;
          });
        }
      } else {
        throw StateError('Upload failed');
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

    final profileAsync = ref.watch(userProfileStreamProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle)),
      body: profileAsync.when(
        data: (profile) {
          if (profile != null) {
            _displayNameController.text = _displayNameController.text.isEmpty
                ? profile.displayName
                : _displayNameController.text;
            _countryCodeController.text = _countryCodeController.text.isEmpty
                ? (profile.countryCode ?? '')
                : _countryCodeController.text;
            _cityController.text = _cityController.text.isEmpty
                ? (profile.city ?? '')
                : _cityController.text;
            _bioController.text = _bioController.text.isEmpty
                ? (profile.bio ?? '')
                : _bioController.text;
            _preferredLanguage = profile.preferredLanguage;
            _experienceLevel = profile.experienceLevel;
            _avatarPhotoUrl = profile.avatarPhotoUrl;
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
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                            backgroundImage: _selectedImageBytes != null
                                ? MemoryImage(_selectedImageBytes!)
                                : (_avatarPhotoUrl != null
                                      ? NetworkImage(_avatarPhotoUrl!)
                                      : null) as ImageProvider?,
                            child: (_selectedImageBytes == null && _avatarPhotoUrl == null)
                                ? Icon(
                                    Icons.person_rounded,
                                    size: 60,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  )
                                : null,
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
                    TextFormField(
                      controller: _countryCodeController,
                      initialValue: null,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 2,
                      decoration: InputDecoration(
                        labelText: l10n.countryCodeLabel,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isNotEmpty && text.length != 2) {
                          return l10n.countryCodeValidationMessage;
                        }
                        return null;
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