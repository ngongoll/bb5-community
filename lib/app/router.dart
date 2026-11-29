import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/activities/presentation/activity_detail_screen.dart';
import '../features/activities/presentation/activities_screen.dart';
import '../features/activities/presentation/create_activity_screen.dart';
import '../features/auth/data/auth_providers.dart';
import '../features/auth/presentation/admin_management_screen.dart';
import '../features/auth/presentation/edit_profile_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/profile_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/community/presentation/communities_screen.dart';
import '../features/community/presentation/create_community_screen.dart';
import '../features/community/presentation/community_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/learning/presentation/learning_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/teams/presentation/create_team_screen.dart';
import '../features/teams/presentation/team_edit_screen.dart';
import '../features/teams/presentation/teams_screen.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  final isLoggedIn = authState.maybeWhen(
    data: (user) => user != null,
    orElse: () => false,
  );

  return GoRouter(
    initialLocation: isLoggedIn ? '/' : '/login',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' || location == '/register';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/teams/create',
        builder: (context, state) => const CreateTeamScreen(),
      ),
      GoRoute(
        path: '/teams/:teamId/edit',
        builder: (context, state) {
          final teamId = state.pathParameters['teamId'];
          return CreateTeamScreen(teamId: teamId);
        },
      ),
      GoRoute(
        path: '/teams/:teamId',
        builder: (context, state) {
          final teamId = state.pathParameters['teamId'];
          return TeamEditScreen(teamId: teamId!);
        },
      ),
      GoRoute(
        path: '/activities/create',
        builder: (context, state) => const CreateActivityScreen(),
      ),
      GoRoute(
        path: '/activities/:activityId',
        builder: (context, state) {
          final activityId = state.pathParameters['activityId'];
          return ActivityDetailScreen(activityId: activityId ?? '');
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/discover',
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/communities',
                builder: (context, state) => const CommunitiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/teams',
                builder: (context, state) => const TeamsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activities',
                builder: (context, state) => ActivitiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/community',
        builder: (context, state) => const CommunityScreen(),
      ),
      GoRoute(
        path: '/communities',
        builder: (context, state) => const CommunitiesScreen(),
      ),
      GoRoute(
        path: '/communities/create',
        builder: (context, state) => const CreateCommunityScreen(),
      ),
      GoRoute(
        path: '/communities/:communityId/edit',
        builder: (context, state) {
          final communityId = state.pathParameters['communityId'];
          return CreateCommunityScreen(communityId: communityId);
        },
      ),
      GoRoute(
        path: '/learning',
        builder: (context, state) => const LearningScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminManagementScreen(),
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context)!;

      return Scaffold(
        appBar: AppBar(title: Text(l10n.pageNotFound)),
        body: Center(child: Text(l10n.pageNotFoundSubtitle)),
      );
    },
  );
});
