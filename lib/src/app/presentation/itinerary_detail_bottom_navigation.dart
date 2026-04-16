import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum ItineraryDetailTab { itinerary, budget, navigate, report }

class ItineraryDetailBottomNavigation extends StatelessWidget {
  const ItineraryDetailBottomNavigation({
    super.key,
    required this.itineraryId,
    required this.currentTab,
    this.routeBasePath,
  });

  final String itineraryId;
  final ItineraryDetailTab currentTab;
  final String? routeBasePath;

  @override
  Widget build(BuildContext context) {
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final basePath = routeBasePath ?? '/itineraries/$itineraryId';
    final items = [
      _DetailTabItem(
        tab: ItineraryDetailTab.itinerary,
        icon: Icons.route_outlined,
        selectedIcon: Icons.route,
        label: isJapanese ? '旅程' : 'Itinerary',
        route: basePath,
      ),
      _DetailTabItem(
        tab: ItineraryDetailTab.budget,
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet,
        label: isJapanese ? '予算' : 'Budget',
        route: '$basePath/budget',
      ),
      _DetailTabItem(
        tab: ItineraryDetailTab.navigate,
        icon: Icons.navigation_outlined,
        selectedIcon: Icons.navigation,
        label: isJapanese ? 'ナビ' : 'Nav',
        route: '$basePath/navigate',
      ),
      _DetailTabItem(
        tab: ItineraryDetailTab.report,
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        label: isJapanese ? 'レポート' : 'Report',
        route: '$basePath/report',
      ),
    ];
    final selectedIndex = items.indexWhere((item) => item.tab == currentTab);

    return NavigationBar(
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (index) => context.go(items[index].route),
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon),
            label: item.label,
            tooltip: item.label,
          ),
      ],
    );
  }
}

class _DetailTabItem {
  const _DetailTabItem({
    required this.tab,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });

  final ItineraryDetailTab tab;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}
