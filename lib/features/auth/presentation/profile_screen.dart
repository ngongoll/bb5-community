import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/country_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../app/app_locale_provider.dart';
import '../data/auth_providers.dart';
import '../domain/user_profile.dart';
import 'profile_interests_card.dart';

extension UserRoleLocalization on UserRole {
  String localizedName(AppLocalizations l10n) {
    switch (this) {
      case UserRole.user:
        return l10n.roleUser;
      case UserRole.teamAdmin:
        return l10n.roleTeamAdmin;
      case UserRole.communityAdmin:
        return l10n.roleCommunityAdmin;
      case UserRole.admin:
        return l10n.roleAdmin;
    }
  }
}

final userProfileStreamProvider = StreamProvider.autoDispose<UserProfile?>((
  ref,
) {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const Stream<UserProfile?>.empty();
  }

  return ref.read(userProfileRepositoryProvider).watchProfile(user.uid);
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeController = ref.watch(appLocaleProvider);
    final currentUser = FirebaseAuth.instance.currentUser;
    final profileAsync = ref.watch(userProfileStreamProvider);

    String _buildAvatarUrl(String url) {
      final ts = DateTime.now().millisecondsSinceEpoch;
      return url.contains('?') ? '$url&ts=$ts' : '$url?ts=$ts';
    }

    // Show loading state while checking auth
    if (currentUser == null) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.notAuthenticatedError),
          ),
        ),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: profileAsync.when(
              data: (profile) {
                debugPrint('=== ProfileScreen build: profile loaded ===');
                debugPrint('  profile: ${profile != null ? "exists" : "null"}');
                debugPrint('  profile.avatarPhotoUrl: ${profile?.avatarPhotoUrl}');
                
                if (profile == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.profileEmptyState),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => context.push('/profile/edit'),
                            icon: const Icon(Icons.edit_rounded),
                            label: Text(l10n.editProfileTitle),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    // Avatar
                    Center(
                      child: profile.avatarPhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                _buildAvatarUrl(profile.avatarPhotoUrl!),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint('=== ProfileScreen avatar load ERROR ===');
                                  debugPrint('  url: ${_buildAvatarUrl(profile.avatarPhotoUrl!)}');
                                  debugPrint('  error: $error');
                                  return Container(
                                    width: 120,
                                    height: 120,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    child: Icon(
                                      Icons.person_rounded,
                                      size: 60,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  );
                                },
                              ),
                            )
                          : CircleAvatar(
                              radius: 60,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              child: Icon(
                                Icons.person_rounded,
                                size: 60,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    profile.displayName,
                                    style:
                                        Theme.of(context).textTheme.headlineSmall,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => context.push('/profile/edit'),
                                  icon: const Icon(Icons.edit_rounded),
                                  tooltip: l10n.editProfileTitle,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(profile.email),
                            const SizedBox(height: 16),
                            _InfoRow(
                              label: l10n.countryCodeLabel,
                              value: CountryService().getLocalizedName(
                                  profile.countryCode ?? '', 'en'),
                            ),
                            _InfoRow(
                              label: l10n.cityLabel,
                              value: profile.city ?? '—',
                            ),
                            _InfoRow(
                              label: l10n.languageLabel,
                              value: profile.preferredLanguage.toUpperCase(),
                            ),
_InfoRow(
                                label: l10n.experienceLabel,
                                value: profile.experienceLevel,
                              ),
                              _InfoRow(
                                  label: l10n.bioLabel, value: profile.bio ?? '—'),
                              _InfoRow(
                                label: l10n.roleLabel,
                                value: profile.role.localizedName(l10n),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    ProfileInterestsCard(
                      selectedIds: profile.interestCategoryIds,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appLanguageLabel,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.appLanguageDescription,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<Locale>(
                              initialValue: localeController.locale,
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                labelText: l10n.appLanguageLabel,
                              ),
                              items: AppLocalizations.supportedLocales
                                  .map(
                                    (locale) => DropdownMenuItem<Locale>(
                                      value: locale,
                                      child: Text(
                                          locale.languageCode.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (locale) async {
                                if (locale != null) {
                                  await ref
                                      .read(appLocaleProvider.notifier)
                                      .setLocale(locale);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              error: (error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('${l10n.profileLoadError}: $error'),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
          // Logout button always visible when authenticated
          Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton.icon(
              onPressed: () async {
                final repository = ref.read(authRepositoryProvider);
                await repository.signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.logoutAction),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
