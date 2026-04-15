import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_localizations.dart';

enum AppTab { bookshelf, itineraries, navigate, settings }

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.currentTab});

  final AppTab currentTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return NavigationBar(
      selectedIndex: currentTab.index,
      onDestinationSelected: (index) => _goToTab(context, AppTab.values[index]),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.menu_book_outlined),
          selectedIcon: const Icon(Icons.menu_book),
          label: l10n.tabBookshelf,
        ),
        NavigationDestination(
          icon: const Icon(Icons.route_outlined),
          selectedIcon: const Icon(Icons.route),
          label: l10n.tabTrips,
        ),
        NavigationDestination(
          icon: const Icon(Icons.navigation_outlined),
          selectedIcon: const Icon(Icons.navigation),
          label: l10n.tabNavigate,
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings),
          label: l10n.tabSettings,
        ),
      ],
    );
  }

  static void _goToTab(BuildContext context, AppTab tab) {
    switch (tab) {
      case AppTab.bookshelf:
        context.go('/bookshelf');
      case AppTab.itineraries:
        context.go('/itineraries');
      case AppTab.navigate:
        context.go('/navigate');
      case AppTab.settings:
        context.go('/settings');
    }
  }
}
