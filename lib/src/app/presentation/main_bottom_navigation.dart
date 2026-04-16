import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum MainTab { itineraries, create, records }

class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({super.key, required this.currentTab});

  final MainTab currentTab;

  @override
  Widget build(BuildContext context) {
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    final items = [
      _MainTabItem(
        tab: MainTab.itineraries,
        icon: Icons.map_outlined,
        selectedIcon: Icons.map,
        label: isJapanese ? '旅程' : 'Trips',
        route: '/itineraries',
      ),
      _MainTabItem(
        tab: MainTab.create,
        icon: Icons.add_circle_outline,
        selectedIcon: Icons.add_circle,
        label: isJapanese ? '新規作成' : 'Create',
        route: '/create',
      ),
      _MainTabItem(
        tab: MainTab.records,
        icon: Icons.collections_bookmark_outlined,
        selectedIcon: Icons.collections_bookmark,
        label: isJapanese ? '記録一覧' : 'Records',
        route: '/records',
      ),
    ];

    return _BottomNavigationShell(
      children: [
        for (final item in items)
          Expanded(
            child: _NavIconButton(
              icon: item.icon,
              selectedIcon: item.selectedIcon,
              label: item.label,
              selected: currentTab == item.tab,
              onPressed: () => context.go(item.route),
            ),
          ),
      ],
    );
  }
}

class _MainTabItem {
  const _MainTabItem({
    required this.tab,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });

  final MainTab tab;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}

class _BottomNavigationShell extends StatelessWidget {
  const _BottomNavigationShell({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.98),
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(height: 70, child: Row(children: children)),
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 42,
                  height: 28,
                  decoration: BoxDecoration(
                    color: selected
                        ? colorScheme.primaryContainer.withValues(alpha: 0.86)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    selected ? selectedIcon : icon,
                    color: selected ? colorScheme.onPrimaryContainer : color,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
