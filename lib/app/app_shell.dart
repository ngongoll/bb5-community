import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWideLayout = MediaQuery.sizeOf(context).width >= 900;

    final destinations = [
      _AppNavItem(label: l10n.home, icon: Icons.home_rounded, route: '/'),
      _AppNavItem(
        label: l10n.discover,
        icon: Icons.explore_rounded,
        route: '/discover',
      ),
      _AppNavItem(
        label: l10n.communities,
        icon: Icons.groups_rounded,
        route: '/communities',
      ),
      _AppNavItem(
        label: l10n.teams,
        icon: Icons.sports_baseball_rounded,
        route: '/teams',
      ),
      _AppNavItem(
        label: l10n.activities,
        icon: Icons.event_available_rounded,
        route: '/activities',
      ),
    ];

    // Clamp currentIndex to valid range
    final currentIndex = navigationShell.currentIndex.clamp(0, destinations.length - 1);
    final body = navigationShell;

    final appBar = AppBar(
      title: Tooltip(
        message: l10n.home,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => navigationShell.goBranch(0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/icons/logo.svg',
                  height: 24,
                  width: 24,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('COMMUNITY'),
              ],
            ),
          ),
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          tooltip: l10n.notifications,
          onPressed: () => context.push('/notifications'),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        IconButton(
          tooltip: l10n.profileTitle,
          onPressed: () => navigationShell.goBranch(5),
          icon: const Icon(Icons.account_circle_rounded),
        ),
      ],
    );

    if (isWideLayout) {
      return Scaffold(
        appBar: appBar,
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: currentIndex,
                onDestinationSelected: (index) =>
                    navigationShell.goBranch(index),
                labelType: NavigationRailLabelType.all,
                minWidth: 180,
                destinations: destinations
                    .map(
                      (destination) => NavigationRailDestination(
                        icon: Icon(destination.icon),
                        label: Text(destination.label),
                      ),
                    )
                    .toList(),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: destinations
            .map(
              (destination) => NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.icon),
                label: destination.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _AppNavItem {
  const _AppNavItem({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}
